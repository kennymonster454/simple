using System;
using System.Diagnostics;
using System.IO;
using System.Windows;
using System.Windows.Input;

namespace SimpleApp
{
    public partial class MainWindow : Window
    {
        private Process shell;

        public MainWindow()
        {
            InitializeComponent();
            Loaded += MainWindow_Loaded;
            Closed += MainWindow_Closed;
        }

        private void MainWindow_Loaded(object sender, RoutedEventArgs e)
        {
            StartSimple();
            CommandBox.Focus();
        }

        private void StartSimple()
        {
            string baseDir = AppDomain.CurrentDomain.BaseDirectory;
            string hostScript = Path.Combine(baseDir, "Run-Simple.ps1");
            string profile = Path.Combine(baseDir, "Microsoft.PowerShell_profile.ps1");

            if (!File.Exists(hostScript) || !File.Exists(profile))
            {
                AppendOutput("Simple could not find its PowerShell profile files. Reinstall the complete release ZIP.");
                StatusText.Text = "Files missing";
                return;
            }

            var start = new ProcessStartInfo
            {
                FileName = "powershell.exe",
                Arguments = "-NoLogo -NoProfile -ExecutionPolicy Bypass -File \"" + hostScript + "\"",
                WorkingDirectory = baseDir,
                UseShellExecute = false,
                CreateNoWindow = true,
                RedirectStandardInput = true,
                RedirectStandardOutput = true,
                RedirectStandardError = true
            };

            shell = new Process { StartInfo = start, EnableRaisingEvents = true };
            shell.OutputDataReceived += Shell_OutputDataReceived;
            shell.ErrorDataReceived += Shell_ErrorDataReceived;
            shell.Exited += Shell_Exited;

            try
            {
                shell.Start();
                shell.BeginOutputReadLine();
                shell.BeginErrorReadLine();
                StatusText.Text = "PowerShell profile loaded";
            }
            catch (Exception ex)
            {
                AppendOutput("Could not start Windows PowerShell: " + ex.Message);
                StatusText.Text = "PowerShell unavailable";
            }
        }

        private void Shell_OutputDataReceived(object sender, DataReceivedEventArgs e)
        {
            if (e.Data != null)
                Dispatcher.BeginInvoke(new Action(() => AppendOutput(e.Data)));
        }

        private void Shell_ErrorDataReceived(object sender, DataReceivedEventArgs e)
        {
            if (e.Data != null)
                Dispatcher.BeginInvoke(new Action(() => AppendOutput(e.Data)));
        }

        private void Shell_Exited(object sender, EventArgs e)
        {
            Dispatcher.BeginInvoke(new Action(() => StatusText.Text = "PowerShell stopped"));
        }

        private void Send_Click(object sender, RoutedEventArgs e)
        {
            SendCommand();
        }

        private void CommandBox_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key == Key.Enter)
            {
                SendCommand();
                e.Handled = true;
            }
        }

        private void SendCommand()
        {
            string command = CommandBox.Text.Trim();
            if (command.Length == 0)
                return;

            if (shell == null || shell.HasExited)
            {
                AppendOutput("Simple's PowerShell session is not running.");
                return;
            }

            AppendOutput("> " + command);
            try
            {
                shell.StandardInput.WriteLine(command);
                shell.StandardInput.Flush();
                CommandBox.Clear();
            }
            catch (Exception ex)
            {
                AppendOutput("Could not send command: " + ex.Message);
            }
        }

        private void AppendOutput(string line)
        {
            OutputBox.AppendText(line + Environment.NewLine);
            OutputBox.ScrollToEnd();
        }

        private void MainWindow_Closed(object sender, EventArgs e)
        {
            try
            {
                if (shell != null && !shell.HasExited)
                {
                    shell.StandardInput.WriteLine("__SIMPLE_APP_EXIT__");
                    shell.StandardInput.Flush();
                    if (!shell.WaitForExit(1200))
                        shell.Kill();
                }
            }
            catch
            {
                try { if (shell != null && !shell.HasExited) shell.Kill(); }
                catch { }
            }
            finally
            {
                if (shell != null)
                    shell.Dispose();
            }
        }
    }
}