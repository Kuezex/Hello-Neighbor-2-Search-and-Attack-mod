// Instalador dos mods do Hello Neighbor 2 Beta: UE4SS + os mods que estavam no jogo de onde ele foi
// gerado (o pacote vai dentro do .exe, no recurso "Payload.zip"). Compila com o csc do .NET Framework 4
// (C# 5): veja Gerar_Instalador.ps1.
//
// Linha de comando (sem janela; o resultado vai para o arquivo de --log):
//   --instalar "<pasta do jogo>" [--limpa] [--sem-backup] [--log arquivo]
//   --desinstalar "<pasta do jogo>" [--log arquivo]
//   --detectar [--log arquivo]          --readme arquivo.txt
//   --pasta "<pasta do jogo>"           (abre a janela com a pasta já escolhida)
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Security.Principal;
using System.Text;
using System.Text.RegularExpressions;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyTitle("Instalador - Mods do Hello Neighbor 2")]
[assembly: AssemblyDescription("Instala o UE4SS e os mods do Hello Neighbor 2 Beta")]
[assembly: AssemblyProduct("Mods do Hello Neighbor 2")]
[assembly: AssemblyVersion("1.0.0.0")]
[assembly: AssemblyFileVersion("1.0.0.0")]

namespace HN2ModsInstaller
{
    class InstallError : Exception
    {
        public InstallError(string msg) : base(msg) { }
    }

    static class Core
    {
        public const string GameExe = "HelloNeighbor2-Win64-Shipping.exe";
        public const string ProcName = "HelloNeighbor2-Win64-Shipping";
        public const string ReadmeEntry = "ue4ss/README_MODS.txt";

        // ---------- pacote ----------
        public static Stream PayloadStream()
        {
            Stream s = Assembly.GetExecutingAssembly().GetManifestResourceStream("Payload.zip");
            if (s == null) throw new InstallError("O pacote de mods não está dentro do instalador (o arquivo pode estar corrompido).");
            return s;
        }

        static string EntryText(string name)
        {
            using (var zip = new ZipArchive(PayloadStream(), ZipArchiveMode.Read))
            {
                var e = zip.GetEntry(name);
                if (e == null) return null;
                using (var r = new StreamReader(e.Open(), Encoding.UTF8)) return r.ReadToEnd();
            }
        }

        public static string ReadmeText()
        {
            return EntryText(ReadmeEntry) ?? "O README não está no pacote.";
        }

        // Mods ligados e desligados, lidos do mods.txt que vai no pacote
        public static string ModsSummary()
        {
            try
            {
                string txt = EntryText("ue4ss/Mods/mods.txt");
                if (txt == null) return "";
                var on = new List<string>();
                var off = new List<string>();
                foreach (var raw in txt.Split('\n'))
                {
                    var m = Regex.Match(raw, @"^\s*([^;:\s][^:]*?)\s*:\s*([01])\s*$");
                    if (!m.Success) continue;
                    if (m.Groups[2].Value == "1") on.Add(m.Groups[1].Value); else off.Add(m.Groups[1].Value);
                }
                string s = "Mods: " + string.Join(", ", on) + ".";
                if (off.Count > 0) s += "\r\nVêm desligados (como no jogo original): " + string.Join(", ", off) + ".";
                return s;
            }
            catch { return ""; }
        }

        // ---------- pasta do jogo ----------
        // Aceita a pasta do jogo, a HelloNeighbor2, a Binaries ou a própria Win64
        public static string FindWin64(string folder)
        {
            if (string.IsNullOrWhiteSpace(folder)) return null;
            folder = folder.Trim().Trim('"');
            string[] tries = {
                folder,
                Path.Combine(folder, "Win64"),
                Path.Combine(folder, "Binaries", "Win64"),
                Path.Combine(folder, "HelloNeighbor2", "Binaries", "Win64"),
            };
            foreach (var t in tries)
            {
                try
                {
                    if (File.Exists(Path.Combine(t, GameExe))) return Path.GetFullPath(t).TrimEnd('\\');
                }
                catch { }
            }
            return null;
        }

        static void AddLib(List<string> libs, string p)
        {
            try
            {
                if (string.IsNullOrEmpty(p)) return;
                p = p.Replace('/', '\\');
                if (!Directory.Exists(p)) return;
                string f = Path.GetFullPath(p).TrimEnd('\\');
                if (!libs.Any(x => string.Equals(x, f, StringComparison.OrdinalIgnoreCase))) libs.Add(f);
            }
            catch { }
        }

        public static List<string> SteamLibraries()
        {
            var roots = new List<string>();
            string[,] keys = {
                { @"HKEY_CURRENT_USER\Software\Valve\Steam", "SteamPath" },
                { @"HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Valve\Steam", "InstallPath" },
                { @"HKEY_LOCAL_MACHINE\SOFTWARE\Valve\Steam", "InstallPath" },
            };
            for (int i = 0; i < keys.GetLength(0); i++)
            {
                try
                {
                    var v = Registry.GetValue(keys[i, 0], keys[i, 1], null) as string;
                    if (!string.IsNullOrEmpty(v)) roots.Add(v);
                }
                catch { }
            }
            roots.Add(@"C:\Program Files (x86)\Steam");
            roots.Add(@"C:\Program Files\Steam");
            var libs = new List<string>();
            foreach (var r in roots)
            {
                AddLib(libs, r);
                try
                {
                    string vdf = Path.Combine(r.Replace('/', '\\'), "steamapps", "libraryfolders.vdf");
                    if (File.Exists(vdf))
                    {
                        foreach (Match m in Regex.Matches(File.ReadAllText(vdf), "\"path\"\\s+\"([^\"]+)\""))
                            AddLib(libs, m.Groups[1].Value.Replace(@"\\", @"\"));
                    }
                }
                catch { }
            }
            try
            {
                foreach (var d in DriveInfo.GetDrives())
                {
                    if (d.DriveType != DriveType.Fixed) continue;
                    AddLib(libs, Path.Combine(d.Name, "SteamLibrary"));
                    AddLib(libs, Path.Combine(d.Name, "Steam"));
                    AddLib(libs, Path.Combine(d.Name, "Games", "Steam"));
                    AddLib(libs, Path.Combine(d.Name, "Jogos", "Steam"));
                }
            }
            catch { }
            return libs;
        }

        // Caminho com as maiúsculas/minúsculas de verdade (o registro da Steam guarda tudo minúsculo)
        public static string RealCase(string path)
        {
            try
            {
                string full = Path.GetFullPath(path).TrimEnd('\\');
                string root = Path.GetPathRoot(full).ToUpperInvariant();
                string cur = root;
                foreach (var part in full.Substring(root.Length).Split(new[] { '\\' }, StringSplitOptions.RemoveEmptyEntries))
                {
                    var hits = Directory.GetFileSystemEntries(cur, part);
                    cur = hits.Length > 0 ? hits[0] : Path.Combine(cur, part);
                }
                return cur;
            }
            catch { return path; }
        }

        // Procura o Hello Neighbor 2 Beta nas bibliotecas da Steam (se só achar o jogo completo, devolve ele)
        public static string DetectGame(out bool isBeta)
        {
            isBeta = false;
            string other = null;
            foreach (var lib in SteamLibraries())
            {
                string beta = Path.Combine(lib, "steamapps", "common", "Hello Neighbor 2 Beta");
                if (FindWin64(beta) != null) { isBeta = true; return RealCase(beta); }
                string full = Path.Combine(lib, "steamapps", "common", "Hello Neighbor 2");
                if (other == null && FindWin64(full) != null) other = RealCase(full);
            }
            return other;
        }

        public static bool GameRunning()
        {
            try { return Process.GetProcessesByName(ProcName).Length > 0; } catch { return false; }
        }

        public static bool IsAdmin()
        {
            try { return new WindowsPrincipal(WindowsIdentity.GetCurrent()).IsInRole(WindowsBuiltInRole.Administrator); }
            catch { return false; }
        }

        static string Stamp() { return DateTime.Now.ToString("yyyy-MM-dd_HH-mm-ss"); }

        static string N(int n, string one, string many) { return n + " " + (n == 1 ? one : many); }

        static bool SameFile(string path, ZipArchiveEntry e)
        {
            if (new FileInfo(path).Length != e.Length) return false;
            using (var sha = SHA256.Create())
            {
                byte[] a, b;
                using (var f = File.OpenRead(path)) a = sha.ComputeHash(f);
                using (var z = e.Open()) b = sha.ComputeHash(z);
                return a.SequenceEqual(b);
            }
        }

        static bool MoveAside(string src, string dst, Action<string> log)
        {
            if (!File.Exists(src) && !Directory.Exists(src)) return false;
            Directory.CreateDirectory(Path.GetDirectoryName(dst));
            if (Directory.Exists(src)) Directory.Move(src, dst); else File.Move(src, dst);
            log("Guardado: " + Path.GetFileName(src) + "  ->  " + dst);
            return true;
        }

        static string NotFound(string folder)
        {
            return "Não achei o Hello Neighbor 2 nesta pasta:\r\n" + folder +
                "\r\n\r\nEscolha a pasta do jogo (a que tem a pasta HelloNeighbor2 dentro), ex.:\r\n" +
                @"C:\Program Files (x86)\Steam\steamapps\common\Hello Neighbor 2 Beta";
        }

        // ---------- instalar ----------
        public static void Install(string folder, bool clean, bool backup, Action<string> log)
        {
            string win64 = FindWin64(folder);
            if (win64 == null) throw new InstallError(NotFound(folder));
            if (GameRunning()) throw new InstallError("O jogo está aberto. Feche o Hello Neighbor 2 e tente de novo.");
            string backupDir = Path.Combine(win64, "HN2Mods_backup_" + Stamp());
            log("Pasta do jogo: " + win64);

            // UE4SS antigo (versão 2: UE4SS.dll e xinput1_3.dll soltos na Win64) carregaria junto com o novo
            if (File.Exists(Path.Combine(win64, "UE4SS.dll")))
            {
                log("Achei um UE4SS antigo solto na pasta Win64: vai para o backup.");
                foreach (var n in new[] { "UE4SS.dll", "xinput1_3.dll", "UE4SS-settings.ini", "UE4SS.log", "Mods" })
                    MoveAside(Path.Combine(win64, n), Path.Combine(backupDir, "ue4ss_antigo", n), log);
            }
            if (clean)
            {
                log("Instalação limpa: o UE4SS e os mods que já estavam vão para o backup.");
                MoveAside(Path.Combine(win64, "ue4ss"), Path.Combine(backupDir, "ue4ss"), log);
                MoveAside(Path.Combine(win64, "dwmapi.dll"), Path.Combine(backupDir, "dwmapi.dll"), log);
            }

            int written = 0, same = 0, saved = 0;
            string root = win64 + "\\";
            using (var zip = new ZipArchive(PayloadStream(), ZipArchiveMode.Read))
            {
                foreach (var e in zip.Entries)
                {
                    if (string.IsNullOrEmpty(e.Name)) continue; // pasta
                    string rel = e.FullName.Replace('/', '\\');
                    string dest = Path.GetFullPath(Path.Combine(win64, rel));
                    if (!dest.StartsWith(root, StringComparison.OrdinalIgnoreCase)) continue;
                    if (File.Exists(dest))
                    {
                        if (SameFile(dest, e)) { same++; continue; }
                        if (backup)
                        {
                            string b = Path.Combine(backupDir, rel);
                            Directory.CreateDirectory(Path.GetDirectoryName(b));
                            File.Copy(dest, b, true);
                            saved++;
                        }
                        File.SetAttributes(dest, FileAttributes.Normal);
                    }
                    Directory.CreateDirectory(Path.GetDirectoryName(dest));
                    using (var src = e.Open())
                    using (var dst = new FileStream(dest, FileMode.Create, FileAccess.Write))
                        src.CopyTo(dst);
                    try { File.SetLastWriteTime(dest, e.LastWriteTime.LocalDateTime); } catch { }
                    written++;
                }
            }
            // pasta dos mods de Blueprint (o BPModLoaderMod procura nela)
            try { Directory.CreateDirectory(Path.GetFullPath(Path.Combine(win64, @"..\..\Content\Paks\LogicMods"))); } catch { }

            log(N(written, "arquivo instalado", "arquivos instalados") + ", " + N(same, "já estava igual", "já estavam iguais") + ".");
            if (saved > 0) log(N(saved, "arquivo antigo guardado", "arquivos antigos guardados") + " em " + backupDir);
            log("Pronto! Abra o jogo pela Steam.");
        }

        // ---------- desinstalar ----------
        public static bool Uninstall(string folder, Action<string> log)
        {
            string win64 = FindWin64(folder);
            if (win64 == null) throw new InstallError(NotFound(folder));
            if (GameRunning()) throw new InstallError("O jogo está aberto. Feche o Hello Neighbor 2 e tente de novo.");
            string dest = Path.Combine(win64, "HN2Mods_desinstalado_" + Stamp());
            bool any = false;
            foreach (var n in new[] { "dwmapi.dll", "ue4ss" })
                if (MoveAside(Path.Combine(win64, n), Path.Combine(dest, n), log)) any = true;
            log(any ? "Desinstalado: o jogo volta ao normal. Nada foi apagado (está em " + dest + ")."
                    : "Não tinha UE4SS nem mods instalados nesta pasta.");
            return any;
        }
    }

    class MainForm : Form
    {
        TextBox pathBox, logBox;
        Label statusLabel;
        CheckBox backupBox, cleanBox;
        Button browseBtn, installBtn, uninstallBtn, readmeBtn, closeBtn;

        public MainForm(string startFolder)
        {
            SuspendLayout();
            AutoScaleDimensions = new SizeF(96F, 96F);
            AutoScaleMode = AutoScaleMode.Dpi;
            Font = new Font("Segoe UI", 9F);
            Text = "Instalador - Mods do Hello Neighbor 2";
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            StartPosition = FormStartPosition.CenterScreen;
            ClientSize = new Size(660, 560);
            try { Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath); } catch { }

            var title = new Label { Text = "Mods do Hello Neighbor 2 (Beta)", Font = new Font("Segoe UI", 14F, FontStyle.Bold), AutoSize = true, Location = new Point(14, 10) };
            var desc = new Label
            {
                Text = "Instala o UE4SS (carregador de mods) e os mesmos mods do jogo de onde este instalador foi feito.\r\n" + Core.ModsSummary(),
                Location = new Point(16, 46), Size = new Size(628, 88)
            };
            var pathLabel = new Label { Text = "Pasta do jogo:", AutoSize = true, Location = new Point(14, 140) };
            pathBox = new TextBox { Location = new Point(16, 160), Size = new Size(522, 25) };
            browseBtn = new Button { Text = "Procurar...", Location = new Point(546, 158), Size = new Size(98, 28) };
            statusLabel = new Label { Location = new Point(16, 192), Size = new Size(628, 36) };
            backupBox = new CheckBox { Text = "Guardar uma cópia dos arquivos que forem substituídos", Checked = true, AutoSize = true, Location = new Point(16, 232) };
            cleanBox = new CheckBox
            {
                Text = "Instalação limpa: guarda o UE4SS e os mods que já estavam numa pasta de backup e instala do zero (o embaralhamento salvo do HiddenItemsMod recomeça)",
                AutoSize = false, Size = new Size(628, 40), Location = new Point(16, 256),
                CheckAlign = ContentAlignment.TopLeft, TextAlign = ContentAlignment.TopLeft
            };
            installBtn = new Button { Text = "Instalar", Location = new Point(16, 304), Size = new Size(130, 34), Font = new Font("Segoe UI", 10F, FontStyle.Bold) };
            uninstallBtn = new Button { Text = "Desinstalar", Location = new Point(154, 304), Size = new Size(130, 34) };
            readmeBtn = new Button { Text = "Abrir README", Location = new Point(292, 304), Size = new Size(130, 34) };
            closeBtn = new Button { Text = "Sair", Location = new Point(544, 304), Size = new Size(100, 34) };
            logBox = new TextBox
            {
                Multiline = true, ReadOnly = true, ScrollBars = ScrollBars.Vertical, WordWrap = true,
                Location = new Point(16, 350), Size = new Size(628, 194), BackColor = SystemColors.Window,
                Font = new Font("Consolas", 9F)
            };
            Controls.AddRange(new Control[] { title, desc, pathLabel, pathBox, browseBtn, statusLabel, backupBox, cleanBox,
                installBtn, uninstallBtn, readmeBtn, closeBtn, logBox });
            CancelButton = closeBtn;

            browseBtn.Click += delegate { Browse(); };
            pathBox.TextChanged += delegate { UpdateStatus(); };
            installBtn.Click += delegate { DoInstall(); };
            uninstallBtn.Click += delegate { DoUninstall(); };
            readmeBtn.Click += delegate { OpenReadme(); };
            closeBtn.Click += delegate { Close(); };
            ResumeLayout(false);
            PerformLayout();

            string found = startFolder;
            if (string.IsNullOrEmpty(found))
            {
                bool beta;
                found = Core.DetectGame(out beta);
            }
            pathBox.Text = found ?? "";
            UpdateStatus();
            if (string.IsNullOrEmpty(found)) Log("Não achei o jogo sozinho: clique em Procurar... e escolha a pasta do Hello Neighbor 2 Beta.");
            else Log("Jogo encontrado: " + found);
            ActiveControl = installBtn.Enabled ? (Control)installBtn : browseBtn;
        }

        void Log(string s)
        {
            logBox.AppendText(s + "\r\n");
            logBox.Update();
        }

        void SetBusy(bool busy)
        {
            Cursor = busy ? Cursors.WaitCursor : Cursors.Default;
            foreach (var b in new Control[] { browseBtn, installBtn, uninstallBtn, readmeBtn, closeBtn, pathBox, backupBox, cleanBox })
                b.Enabled = !busy;
            if (!busy) UpdateStatus();
            Application.DoEvents();
        }

        void UpdateStatus()
        {
            string win64 = Core.FindWin64(pathBox.Text);
            if (win64 == null)
            {
                statusLabel.ForeColor = Color.Firebrick;
                statusLabel.Text = "Não achei o jogo nesta pasta. Escolha a pasta \"Hello Neighbor 2 Beta\" (a que tem a pasta HelloNeighbor2 dentro).";
                installBtn.Enabled = uninstallBtn.Enabled = false;
                return;
            }
            installBtn.Enabled = uninstallBtn.Enabled = true;
            bool has = File.Exists(Path.Combine(win64, "dwmapi.dll")) || Directory.Exists(Path.Combine(win64, "ue4ss"));
            bool beta = win64.IndexOf("Hello Neighbor 2 Beta", StringComparison.OrdinalIgnoreCase) >= 0;
            statusLabel.ForeColor = beta ? Color.DarkGreen : Color.DarkOrange;
            statusLabel.Text = (beta ? "Jogo encontrado." : "Achei o Hello Neighbor 2, mas estes mods foram feitos para o Hello Neighbor 2 Beta: podem não funcionar nesta versão.")
                + (has ? " Já tem UE4SS/mods aqui: eles serão atualizados." : " Ainda não tem mods instalados aqui.");
        }

        void Browse()
        {
            using (var dlg = new FolderBrowserDialog())
            {
                dlg.Description = "Escolha a pasta do Hello Neighbor 2 Beta (a que tem a pasta HelloNeighbor2 dentro)";
                dlg.ShowNewFolderButton = false;
                if (Directory.Exists(pathBox.Text)) dlg.SelectedPath = pathBox.Text;
                if (dlg.ShowDialog(this) == DialogResult.OK) pathBox.Text = dlg.SelectedPath;
            }
        }

        void DoInstall()
        {
            SetBusy(true);
            try
            {
                Log("--- Instalando ---");
                Core.Install(pathBox.Text, cleanBox.Checked, backupBox.Checked, Log);
                SetBusy(false);
                if (MessageBox.Show(this, "Mods instalados!\r\n\r\nAbra o Hello Neighbor 2 pela Steam.\r\nQuer abrir o README com todos os comandos?",
                        Text, MessageBoxButtons.YesNo, MessageBoxIcon.Information) == DialogResult.Yes)
                    OpenReadme();
            }
            catch (UnauthorizedAccessException ex) { SetBusy(false); NeedAdmin(ex); }
            catch (Exception ex) { SetBusy(false); ShowError(ex); }
            finally { if (Cursor == Cursors.WaitCursor) SetBusy(false); }
        }

        void DoUninstall()
        {
            if (MessageBox.Show(this, "Tirar o UE4SS e todos os mods deste jogo?\r\n\r\nNada é apagado: tudo vai para uma pasta HN2Mods_desinstalado dentro da pasta Win64 do jogo.",
                    Text, MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;
            SetBusy(true);
            try
            {
                Log("--- Desinstalando ---");
                bool any = Core.Uninstall(pathBox.Text, Log);
                SetBusy(false);
                MessageBox.Show(this, any ? "Mods desinstalados. O jogo volta ao normal." : "Não tinha mods instalados nesta pasta.",
                    Text, MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
            catch (UnauthorizedAccessException ex) { SetBusy(false); NeedAdmin(ex); }
            catch (Exception ex) { SetBusy(false); ShowError(ex); }
            finally { if (Cursor == Cursors.WaitCursor) SetBusy(false); }
        }

        void ShowError(Exception ex)
        {
            bool known = ex is InstallError;
            Log("ERRO: " + (known ? ex.Message : ex.ToString()));
            string msg = known ? ex.Message
                : ex is IOException ? "Não consegui mexer num arquivo:\r\n" + ex.Message + "\r\n\r\nFeche o jogo e tente de novo."
                : "Erro: " + ex.Message;
            MessageBox.Show(this, msg, Text, MessageBoxButtons.OK, known ? MessageBoxIcon.Warning : MessageBoxIcon.Error);
        }

        void NeedAdmin(Exception ex)
        {
            Log("Sem permissão: " + ex.Message);
            if (Core.IsAdmin())
            {
                MessageBox.Show(this, "O Windows não deixou mexer na pasta do jogo:\r\n" + ex.Message, Text, MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            if (MessageBox.Show(this, "O Windows não deixou mexer na pasta do jogo.\r\nAbrir o instalador como administrador?",
                    Text, MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;
            try
            {
                var psi = new ProcessStartInfo(Application.ExecutablePath, "--pasta \"" + pathBox.Text.Trim().TrimEnd('\\') + "\"");
                psi.UseShellExecute = true;
                psi.Verb = "runas";
                Process.Start(psi);
                Close();
            }
            catch (Exception e2) { Log("Não abriu como administrador: " + e2.Message); }
        }

        void OpenReadme()
        {
            try
            {
                string p = Path.Combine(Path.GetTempPath(), "README - Mods do Hello Neighbor 2.txt");
                File.WriteAllText(p, Core.ReadmeText(), new UTF8Encoding(true));
                Process.Start("notepad.exe", "\"" + p + "\"");
            }
            catch (Exception ex) { Log("Não consegui abrir o README: " + ex.Message); }
        }
    }

    static class Program
    {
        [DllImport("user32.dll")]
        static extern bool SetProcessDPIAware();

        [STAThread]
        static int Main(string[] args)
        {
            string pasta = null, instalar = null, desinstalar = null, logFile = null, print = null, readme = null;
            bool limpa = false, semBackup = false, detectar = false;
            for (int i = 0; i < args.Length; i++)
            {
                string a = args[i].ToLowerInvariant();
                string next = i + 1 < args.Length ? args[i + 1] : null;
                if (a == "--pasta" && next != null) { pasta = next; i++; }
                else if (a == "--instalar" && next != null) { instalar = next; i++; }
                else if (a == "--desinstalar" && next != null) { desinstalar = next; i++; }
                else if (a == "--log" && next != null) { logFile = next; i++; }
                else if (a == "--print" && next != null) { print = next; i++; }
                else if (a == "--readme" && next != null) { readme = next; i++; }
                else if (a == "--limpa") limpa = true;
                else if (a == "--sem-backup") semBackup = true;
                else if (a == "--detectar") detectar = true;
            }

            if (instalar != null || desinstalar != null || detectar || readme != null)
            {
                var sb = new StringBuilder();
                Action<string> log = delegate(string s) { sb.AppendLine(s); };
                int code = 0;
                try
                {
                    if (detectar)
                    {
                        bool beta;
                        string g = Core.DetectGame(out beta);
                        log("detectado=" + (g ?? "(nada)") + " | beta=" + beta + " | bibliotecas=" + string.Join(";", Core.SteamLibraries()));
                    }
                    if (readme != null) File.WriteAllText(readme, Core.ReadmeText(), new UTF8Encoding(true));
                    if (instalar != null) Core.Install(instalar, limpa, !semBackup, log);
                    if (desinstalar != null) Core.Uninstall(desinstalar, log);
                }
                catch (Exception ex) { log("ERRO: " + ex.Message); code = 1; }
                if (logFile != null) File.WriteAllText(logFile, sb.ToString(), new UTF8Encoding(true));
                return code;
            }

            try { SetProcessDPIAware(); } catch { }
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            var form = new MainForm(pasta);
            if (print != null)
            {
                // imagem da janela (para conferir o layout sem abrir nada na tela)
                form.StartPosition = FormStartPosition.Manual;
                form.Location = new Point(-6000, -6000);
                form.ShowInTaskbar = false;
                form.Show();
                Application.DoEvents();
                using (var bmp = new Bitmap(form.Width, form.Height))
                {
                    form.DrawToBitmap(bmp, new Rectangle(0, 0, form.Width, form.Height));
                    bmp.Save(print, System.Drawing.Imaging.ImageFormat.Png);
                }
                form.Close();
                return 0;
            }
            Application.Run(form);
            return 0;
        }
    }
}
