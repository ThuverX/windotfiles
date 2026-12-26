// The few things waku cannot do itself. start.ps1 compiles this with the C# compiler that comes with
// Windows, so keep it to C# 5.
//
//   win11-helper attend [keys] [levels]    stays with the shell: takes the border off the taskbar, keeps
//                                          that of Windows hidden, tells which waku this is, in which
//                                          language you type and which apps use the microphone or camera.
//                                          With "keys" also about the Windows key (see WinKey), and with
//                                          "levels" about the volume keys and brightness (see Brightness)
//   win11-helper guard <program> <args>    runs the shell, and starts it again after a crash
//   win11-helper press D | Tab | R | Space presses that key together with the Windows key
//   win11-helper end <window>              ends the program a window belongs to
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using Microsoft.Win32;

namespace Win11 {
  static class Program {
    static int Main(string[] args) {
      string verb = args.Length > 0 ? args[0] : "";
      if (verb == "attend") return Attendant.Stay(Array.IndexOf(args, "keys") > 0, Array.IndexOf(args, "levels") > 0);
      if (verb == "guard" && args.Length > 1) return Guard.Run(args);
      if (verb == "press" && args.Length > 1) return Shortcut.Press(args[1]);
      if (verb == "end" && args.Length > 1) return Tasks.End(new IntPtr(long.Parse(args[1])));
      return 2;
    }
  }

  // Lives as long as the shell that started it.
  static class Attendant {
    public static int Stay(bool withKeys, bool withLevels) {
      int shell = Parent();
      if (shell == 0) return 1;
      Thread watch = new Thread(delegate() {
        try { Process.GetProcessById(shell).WaitForExit(); } catch (ArgumentException) { }
        Environment.Exit(0);                         // the keys have to go back to Windows
      });
      watch.IsBackground = true;
      watch.Start();

      SetProcessDPIAware();
      Shell.Tell("waku " + Shell.Version(shell));
      if ((withKeys || withLevels) && !Keyboard.Listen(withKeys, withLevels)) return 1;
      Border.Watch(shell);
      Taskbar.KeepHidden(shell);
      Language.Watch();
      InUse.Watch();
      if (withLevels) Brightness.Watch();
      Message message;
      while (GetMessage(out message, IntPtr.Zero, 0, 0) > 0) {
        if (message.Id == 0x113 && !Taskbar.Timed(message.W) && !Language.Timed(message.W)) Border.Remove();    // WM_TIMER
        DispatchMessage(ref message);
      }
      return 0;
    }

    static int Parent() {
      ProcessInfo info = new ProcessInfo();
      int size;
      if (NtQueryInformationProcess(Process.GetCurrentProcess().Handle, 0, ref info, Marshal.SizeOf(info), out size) != 0) return 0;
      return info.Parent.ToInt32();
    }

    [StructLayout(LayoutKind.Sequential)] struct Message { public IntPtr Window; public uint Id; public IntPtr W, L; public uint Time; public int X, Y; }
    [StructLayout(LayoutKind.Sequential)] struct ProcessInfo { public IntPtr Status, Peb, A, B, Id, Parent; }
    [DllImport("user32.dll")] static extern int GetMessage(out Message message, IntPtr window, uint first, uint last);
    [DllImport("user32.dll")] static extern IntPtr DispatchMessage(ref Message message);
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("ntdll.dll")] static extern int NtQueryInformationProcess(IntPtr process, int kind, ref ProcessInfo info, int size, out int used);
  }

  // The way to the shell: it reads what is printed here, a line at a time.
  public static class Shell {
    static readonly object one = new object();       // more than one thread has something to say
    static TextWriter writer;
    public static void Tell(string line) { lock (one) Write(line); }
    static void Write(string line) {
      if (writer == null) {
        StreamWriter stream = new StreamWriter(Console.OpenStandardOutput(), new UTF8Encoding(false));
        stream.AutoFlush = true;
        writer = stream;
      }
      try { writer.WriteLine(line); } catch (IOException) { Environment.Exit(0); }
    }
    // The file itself does not say which version it is, but its folder does: Windows names that after it. For one
    // that was not installed the day it was made has to do.
    public static string Version(int process) {
      try {
        string file = Process.GetProcessById(process).MainModule.FileName;
        string named = Named(file);
        return named != "" ? named : "of-" + File.GetLastWriteTime(file).ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
      } catch (Exception) { return ""; }              // it is gone, or not ours to look at
    }
    public static string Named(string file) {
      return Regex.Match(file, @"\\WindowsApps\\[^\\]+?_(\d+(?:\.\d+)+)_").Groups[1].Value;
    }
  }

  // The language you type in belongs to the window in front, and Windows does not say when it changes. So this looks
  // now and then, but only when there is more than one to choose from.
  static class Language {
    static IntPtr timer;
    static string said = "";
    static int rounds;

    public static void Watch() { timer = SetTimer(IntPtr.Zero, IntPtr.Zero, 400, IntPtr.Zero); }
    public static bool Timed(IntPtr id) {
      if (timer == IntPtr.Zero || id != timer) return false;
      if (said == "" && rounds++ % 25 != 0) return true;           // with one, every ten seconds is enough
      string now = Count() < 2 ? "" : Now();
      if (now == said) return true;
      Shell.Tell(now == "" ? "language" : now);
      said = now;
      return true;
    }
    static int Count() {
      IntPtr[] all = new IntPtr[32];
      HashSet<int> languages = new HashSet<int>();
      for (int i = GetKeyboardLayoutList(all.Length, all) - 1; i >= 0; i--) languages.Add((int)(all[i].ToInt64() & 0xFFFF));
      return languages.Count;
    }
    static string Now() {
      int language = (int)(GetKeyboardLayout(GetWindowThreadProcessId(GetForegroundWindow(), IntPtr.Zero)).ToInt64() & 0xFFFF);
      return language == 0 ? said : Describe(language);
    }
    public static string Describe(int language) {
      try {
        CultureInfo culture = new CultureInfo(language);
        return "language " + culture.TwoLetterISOLanguageName + " " + culture.EnglishName;
      } catch (ArgumentException) { return ""; }
    }
    [DllImport("user32.dll")] static extern IntPtr SetTimer(IntPtr window, IntPtr id, uint wait, IntPtr proc);
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, IntPtr nothing);
    [DllImport("user32.dll")] static extern IntPtr GetKeyboardLayout(uint thread);
    [DllImport("user32.dll")] static extern int GetKeyboardLayoutList(int size, [Out] IntPtr[] list);
  }

  // waku gives every blurred window the thin border of Windows. Along the top of the taskbar that looks
  // like a gap, so this takes it off there. The taskbar is the one window that goes on below the screen.
  static class Border {
    static uint shell;
    static IntPtr timer;
    static readonly EventProc onEvent = OnEvent;     // kept here, or they would be cleaned up
    static readonly WindowProc onWindow = OnWindow;

    public static void Watch(int process) {
      shell = (uint)process;
      // From a window that shows to one that moves
      SetWinEventHook(0x8002, 0x800B, IntPtr.Zero, onEvent, shell, 0, 0);
      Soon();
    }
    // A moment later, because waku decorates a window around the time it shows it
    static void Soon() { timer = SetTimer(IntPtr.Zero, timer, 200, IntPtr.Zero); }

    static void OnEvent(IntPtr hook, uint what, IntPtr window, int part, int child, uint thread, uint time) {
      if (part == 0 && window != IntPtr.Zero && IsTaskbar(window)) Soon();
    }
    public static void Remove() {
      KillTimer(IntPtr.Zero, timer);
      timer = IntPtr.Zero;
      EnumWindows(onWindow, IntPtr.Zero);
    }
    static bool OnWindow(IntPtr window, IntPtr nothing) {
      uint process;
      GetWindowThreadProcessId(window, out process);
      if (process == shell && IsWindowVisible(window) && IsTaskbar(window)) {
        uint none = 0xFFFFFFFE;
        DwmSetWindowAttribute(window, 34, ref none, 4);      // DWMWA_BORDER_COLOR
      }
      return true;
    }
    static bool IsTaskbar(IntPtr window) {
      Box box;
      Screen screen = new Screen();
      screen.Size = Marshal.SizeOf(screen);
      return GetWindowRect(window, out box) && GetMonitorInfo(MonitorFromWindow(window, 2), ref screen)
        && box.Bottom > screen.All.Bottom && box.Top < screen.All.Bottom && box.Bottom - box.Top < 300;
    }

    delegate void EventProc(IntPtr hook, uint what, IntPtr window, int part, int child, uint thread, uint time);
    delegate bool WindowProc(IntPtr window, IntPtr more);
    [StructLayout(LayoutKind.Sequential)] struct Box { public int Left, Top, Right, Bottom; }
    [StructLayout(LayoutKind.Sequential)] struct Screen { public int Size; public Box All, Work; public uint Flags; }
    [DllImport("user32.dll")] static extern IntPtr SetWinEventHook(uint first, uint last, IntPtr module, EventProc proc, uint process, uint thread, uint flags);
    [DllImport("user32.dll")] static extern IntPtr SetTimer(IntPtr window, IntPtr id, uint wait, IntPtr proc);
    [DllImport("user32.dll")] static extern bool KillTimer(IntPtr window, IntPtr id);
    [DllImport("user32.dll")] static extern bool EnumWindows(WindowProc proc, IntPtr more);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr window);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr window, out Box box);
    [DllImport("user32.dll")] static extern IntPtr MonitorFromWindow(IntPtr window, uint how);
    [DllImport("user32.dll")] static extern bool GetMonitorInfo(IntPtr monitor, ref Screen screen);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out uint process);
    [DllImport("dwmapi.dll")] static extern int DwmSetWindowAttribute(IntPtr window, int what, ref uint value, int size);
  }

  // What to do with a key.
  public enum Verdict {
    Pass,      // nothing to do with us
    Swallow,   // ours, and Windows should not see it
    Start,     // the Windows key was tapped by itself
    App,       // Windows key and a number; WinKey.Number says which
    Volume     // a volume key; WinKey.Number is 1 for up, -1 for down and 0 for mute
  }

  // Decides what a key press means. Knows nothing of Windows, so check.py can test it.
  public class WinKey {
    const int LeftWin = 0x5B, RightWin = 0x5C, Mute = 0xAD, Up = 0xAF;
    public bool Apps = true, Levels;                 // which keys are ours
    bool held, alone;
    readonly HashSet<int> swallowed = new HashSet<int>();
    public int Number;

    public static bool IsWin(int key) { return key == LeftWin || key == RightWin; }

    // `winDown` and `others` are what Windows says about the keyboard right now: is the Windows key
    // down, and is Ctrl, Alt or Shift. After Win+L we never see the key come up, so we have to ask.
    public Verdict Press(int key, bool winDown, bool others) {
      if (IsWin(key)) {
        if (!held || !winDown) { held = true; alone = !others; }
        return Verdict.Pass;
      }
      if (held && !winDown) held = alone = false;
      if (!held) {
        if (!Levels || others || key < Mute || key > Up) return Verdict.Pass;
        bool repeats = !swallowed.Add(key);
        if (repeats && key == Mute) return Verdict.Swallow;
        Number = key == Mute ? 0 : key == Up ? 1 : -1;
        return Verdict.Volume;
      }
      alone = false;
      if (swallowed.Contains(key)) return Verdict.Swallow;      // the key repeats while it is down
      if (!Apps || key < '1' || key > '9' || others) return Verdict.Pass;
      swallowed.Add(key);
      Number = key - '0';
      return Verdict.App;
    }

    public Verdict Release(int key) {
      if (IsWin(key)) {
        bool tapped = held && alone;
        held = alone = false;
        return tapped && Apps ? Verdict.Start : Verdict.Pass;
      }
      return swallowed.Remove(key) ? Verdict.Swallow : Verdict.Pass;
    }

    public void Click() { alone = false; }
  }

  // Listens to the keyboard and prints "start", "app 3" or "volume -1" for the shell to read. Nothing else is
  // printed or kept. Does not see keys while a program runs as administrator in front.
  static class Keyboard {
    const int KeyboardHook = 13;
    const int NoKey = 0xE8;                          // a code no key has
    static readonly IntPtr Ours = new IntPtr(0x57313148);
    static readonly WinKey keys = new WinKey();
    static readonly HookProc proc = OnKey;           // kept here, or it would be cleaned up

    public static bool Listen(bool apps, bool levels) {
      keys.Apps = apps;
      keys.Levels = levels;
      return SetWindowsHookEx(KeyboardHook, proc, GetModuleHandle(null), 0) != IntPtr.Zero;
    }

    static bool Down(int key) { return (GetAsyncKeyState(key) & 0x8000) != 0; }

    static IntPtr OnKey(int code, IntPtr what, IntPtr where) {
      if (code != 0) return CallNextHookEx(IntPtr.Zero, code, what, where);
      KeyEvent key = (KeyEvent)Marshal.PtrToStructure(where, typeof(KeyEvent));
      if (key.Extra == Ours) return CallNextHookEx(IntPtr.Zero, code, what, where);

      int number = (int)what;
      bool pressed = number == 0x100 || number == 0x104;       // WM_KEYDOWN, WM_SYSKEYDOWN
      Verdict verdict = pressed
        ? keys.Press((int)key.Code, Down(0x5B) || Down(0x5C), Down(0x10) || Down(0x11) || Down(0x12))
        : keys.Release((int)key.Code);

      switch (verdict) {
        case Verdict.Swallow:
          return new IntPtr(1);
        case Verdict.Start:
          // Windows opens its own Start when the key comes up with nothing pressed in between. So
          // something is: a key that does not exist. Then the real key comes up.
          Send(NoKey, false); Send(NoKey, true); Send((int)key.Code, true);
          Tell("start");
          return new IntPtr(1);
        case Verdict.App:
          Send(NoKey, false); Send(NoKey, true);
          Tell("app " + keys.Number);
          return new IntPtr(1);
        case Verdict.Volume:
          Shell.Tell("volume " + keys.Number);
          return new IntPtr(1);
        default:
          return CallNextHookEx(IntPtr.Zero, code, what, where);
      }
    }

    static void Tell(string line) {
      AllowSetForegroundWindow(-1);                  // or the shell may not take the focus
      Shell.Tell(line);
    }

    public static void Send(int key, bool up) {
      Input input = new Input();
      input.Type = 1;
      input.Key.Code = (ushort)key;
      input.Key.Flags = (up ? 2u : 0u) | (WinKey.IsWin(key) ? 1u : 0u);
      input.Key.Extra = Ours;
      SendInput(1, new Input[] { input }, Marshal.SizeOf(typeof(Input)));
    }

    delegate IntPtr HookProc(int code, IntPtr what, IntPtr where);
    [StructLayout(LayoutKind.Sequential)] struct KeyEvent { public uint Code, Scan, Flags, Time; public IntPtr Extra; }
    [StructLayout(LayoutKind.Sequential)] struct KeyInput { public ushort Code, Scan; public uint Flags, Time; public IntPtr Extra; }
    [StructLayout(LayoutKind.Sequential)] struct Input { public uint Type; public KeyInput Key; long padding; }
    [DllImport("user32.dll", SetLastError = true)] static extern IntPtr SetWindowsHookEx(int kind, HookProc proc, IntPtr module, uint thread);
    [DllImport("user32.dll")] static extern IntPtr CallNextHookEx(IntPtr hook, int code, IntPtr what, IntPtr where);
    [DllImport("user32.dll")] static extern short GetAsyncKeyState(int key);
    [DllImport("user32.dll")] static extern uint SendInput(uint count, Input[] inputs, int size);
    [DllImport("user32.dll")] static extern bool AllowSetForegroundWindow(int process);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] static extern IntPtr GetModuleHandle(string name);
  }

  // Show desktop, Task view, Run and the next language, the way Windows itself is asked for them.
  static class Shortcut {
    const int Win = 0x5B;
    public static int Press(string name) {
      int key = name == "Tab" ? 0x09 : name == "Space" ? 0x20 : name.Length == 1 ? char.ToUpperInvariant(name[0]) : 0;
      if (key == 0) return 2;
      if (key == 'D' && FrontIsAdministrator()) {
        // Windows ignores our keys then. This is what a click in the corner of its own taskbar does.
        PostMessage(FindWindow("Shell_TrayWnd", null), 0x111, new IntPtr(407), IntPtr.Zero);
        return 0;
      }
      Keyboard.Send(Win, false);
      Keyboard.Send(key, false);
      Keyboard.Send(key, true);
      Keyboard.Send(Win, true);
      return 0;
    }
    static bool FrontIsAdministrator() {
      uint id;
      GetWindowThreadProcessId(GetForegroundWindow(), out id);
      if (id == 0) return false;
      IntPtr process = OpenProcess(0x400, false, id);        // refused for a program above us
      if (process == IntPtr.Zero) return true;
      CloseHandle(process);
      return false;
    }
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out uint process);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string name, string title);
    [DllImport("user32.dll")] static extern bool PostMessage(IntPtr window, uint message, IntPtr w, IntPtr l);
    [DllImport("kernel32.dll")] static extern IntPtr OpenProcess(uint rights, bool inherit, uint process);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr handle);
  }

  // Decides whether a program that crashed gets another chance: not after three times in a minute.
  public class Patience {
    readonly List<DateTime> crashes = new List<DateTime>();
    public bool Again(DateTime now) {
      crashes.RemoveAll(delegate(DateTime then) { return now - then > TimeSpan.FromMinutes(1); });
      crashes.Add(now);
      return crashes.Count < 3;
    }
  }

  static class Guard {
    public static int Run(string[] args) {
      ProcessStartInfo start = new ProcessStartInfo(args[1], Join(args, 2));
      start.UseShellExecute = false;
      start.WorkingDirectory = Path.GetDirectoryName(args[1]);
      Patience patience = new Patience();
      while (true) {
        using (Process shell = Process.Start(start)) {
          shell.WaitForExit();
          if (shell.ExitCode == 0) return 0;         // it was asked to quit
        }
        if (!patience.Again(DateTime.UtcNow)) break;
        Thread.Sleep(500);
      }
      Taskbar.GiveBack();
      MessageBox(IntPtr.Zero, "The shell stopped three times in a minute, so the Windows taskbar is back.\n\nlogs\\waku.log in its folder may say why. Run start.ps1 to try again.", "win11", 0x30);
      return 1;
    }

    // The arguments as one line, by the rules Windows programs read them with.
    public static string Join(string[] args, int from) {
      StringBuilder line = new StringBuilder();
      for (int i = from; i < args.Length; i++) {
        if (line.Length > 0) line.Append(' ');
        if (args[i].Length > 0 && args[i].IndexOfAny(new char[] { ' ', '\t', '"' }) < 0) { line.Append(args[i]); continue; }
        line.Append('"');
        int slashes = 0;
        foreach (char c in args[i]) {
          if (c == '\\') { slashes++; continue; }
          line.Append('\\', c == '"' ? slashes * 2 + 1 : slashes).Append(c);
          slashes = 0;
        }
        line.Append('\\', slashes * 2).Append('"');
      }
      return line.ToString();
    }
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int MessageBox(IntPtr owner, string text, string title, uint kind);
  }

  // The taskbar of Windows, which waku hides while it runs. It leaves a note of what it did.
  static class Taskbar {
    static readonly string note = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "waku", "taskbar_hidden.marker");
    static Process shell;
    static IntPtr timer;
    static readonly EventProc onShow = OnShow;       // kept here, or it would be cleaned up

    // Windows shows it again now and then, when a program wants attention or the desktop changes size.
    // waku looks once a second; this hides it at once, so you do not see it come by.
    public static void KeepHidden(int process) {
      shell = Process.GetProcessById(process);
      SetWinEventHook(0x8002, 0x8002, IntPtr.Zero, onShow, 0, 0, 0);
    }
    static void OnShow(IntPtr hook, uint what, IntPtr window, int part, int child, uint thread, uint time) {
      if (part != 0 || window == IntPtr.Zero) return;
      StringBuilder name = new StringBuilder(64);
      GetClassName(window, name, name.Capacity);
      string kind = name.ToString();
      // A short wait: when waku stops it shows the taskbar first and takes its note away after that.
      if (kind == "Shell_TrayWnd" || kind == "Shell_SecondaryTrayWnd") timer = SetTimer(IntPtr.Zero, timer, 60, IntPtr.Zero);
    }
    // Was it our timer? Then hide what came back.
    public static bool Timed(IntPtr id) {
      if (timer == IntPtr.Zero || id != timer) return false;
      KillTimer(IntPtr.Zero, timer);
      timer = IntPtr.Zero;
      if (File.Exists(note) && !shell.HasExited && File.ReadAllText(note).Contains("windows_were_visible=1")) Show(0);
      return true;
    }
    static void Show(int how) {
      foreach (string kind in new string[] { "Shell_TrayWnd", "Shell_SecondaryTrayWnd" }) {
        IntPtr window = IntPtr.Zero;                 // one for each screen, and waku has a hidden one too
        while ((window = FindWindowEx(IntPtr.Zero, window, kind, null)) != IntPtr.Zero) {
          int owner;
          GetWindowThreadProcessId(window, out owner);
          if ((how != 0 || IsWindowVisible(window)) && (shell == null || owner != shell.Id)) ShowWindow(window, how);
        }
      }
    }

    // Undoes what waku did, from its note.
    public static void GiveBack() {
      if (!File.Exists(note)) return;
      string text = File.ReadAllText(note);
      if (text.Contains("windows_were_visible=1")) Show(8);
      if (text.Contains("previous_autohide=0")) {
        BarData data = new BarData();
        data.Size = Marshal.SizeOf(data);
        data.Window = FindWindow("Shell_TrayWnd", null);
        data.State = new IntPtr(SHAppBarMessage(4, ref data).ToInt64() & ~1L);
        SHAppBarMessage(10, ref data);
      }
      File.Delete(note);
    }
    delegate void EventProc(IntPtr hook, uint what, IntPtr window, int part, int child, uint thread, uint time);
    [DllImport("user32.dll")] static extern IntPtr SetWinEventHook(uint first, uint last, IntPtr module, EventProc proc, uint process, uint thread, uint flags);
    [DllImport("user32.dll")] static extern IntPtr SetTimer(IntPtr window, IntPtr id, uint wait, IntPtr proc);
    [DllImport("user32.dll")] static extern bool KillTimer(IntPtr window, IntPtr id);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr window, StringBuilder name, int size);
    [DllImport("user32.dll")] static extern int GetWindowThreadProcessId(IntPtr window, out int process);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr window);
    [StructLayout(LayoutKind.Sequential)] struct BarData { public int Size; public IntPtr Window; public uint Callback, Edge; public int Left, Top, Right, Bottom; public IntPtr State; }
    [DllImport("shell32.dll")] static extern IntPtr SHAppBarMessage(uint message, ref BarData data);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string name, string title);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string name, string title);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr window, int how);
  }

  // The popup of Windows for brightness. The keys for that do not come by as keys, so this waits for the brightness
  // to change while the popup comes up, hides it and tells the shell to show its own. When it does not find it,
  // nothing happens and you see that of Windows.
  static class Brightness {
    static readonly object one = new object();
    static readonly EventProc onShow = OnShow;       // kept here, or they would be cleaned up
    static readonly PowerProc onChange = OnChange;
    static Guid level = new Guid("aded5e82-b909-4619-9949-f5d71dac0bcb");
    static IntPtr popup;
    static long shown = -100000, changed = -100000, hidden = -100000;     // when, in milliseconds
    static bool known;                               // Windows starts with telling how bright it is

    public static void Watch() {
      SetWinEventHook(0x8002, 0x8002, IntPtr.Zero, onShow, 0, 0, 0);
      Subscription wish = new Subscription();
      wish.Proc = onChange;
      IntPtr handle;
      PowerSettingRegisterNotification(ref level, 2, ref wish, out handle);
    }
    static void OnShow(IntPtr hook, uint what, IntPtr window, int part, int child, uint thread, uint time) {
      if (part != 0 || window == IntPtr.Zero || !IsPopup(window, thread)) return;
      lock (one) {
        popup = window;
        shown = GetTickCount64();
        if (shown - changed < 3000) Hide();
      }
    }
    static uint OnChange(IntPtr nothing, uint type, IntPtr setting) {
      lock (one) {
        if (!known) { known = true; return 0; }
        changed = GetTickCount64();
        if (changed - shown < 1500 || changed - hidden < 5000) Hide();
      }
      return 0;
    }
    static void Hide() {
      hidden = GetTickCount64();
      changed = hidden;                              // still pressing, also when it can go no further
      ShowWindowAsync(popup, 0);
      Shell.Tell("brightness");
    }
    // Task view and the snap layouts are the same kind of window. Those are large, or their thread says what it is for.
    static bool IsPopup(IntPtr window, uint thread) {
      StringBuilder name = new StringBuilder(64);
      GetClassName(window, name, name.Capacity);
      if (name.ToString() != "XamlExplorerHostIslandWindow") return false;
      Box box;
      if (!GetWindowRect(window, out box)) return false;
      if (box.Right - box.Left > GetSystemMetrics(0) / 2 || box.Bottom - box.Top > GetSystemMetrics(1) / 3) return false;
      string purpose = Purpose(thread);
      return purpose.IndexOf("Multitasking", StringComparison.OrdinalIgnoreCase) < 0 && purpose.IndexOf("Snap", StringComparison.OrdinalIgnoreCase) < 0;
    }
    static string Purpose(uint thread) {
      IntPtr handle = OpenThread(0x800, false, thread), text;
      if (handle == IntPtr.Zero) return "";
      try {
        if (GetThreadDescription(handle, out text) < 0) return "";
        string said = Marshal.PtrToStringUni(text) ?? "";
        LocalFree(text);
        return said;
      } finally { CloseHandle(handle); }
    }

    delegate void EventProc(IntPtr hook, uint what, IntPtr window, int part, int child, uint thread, uint time);
    delegate uint PowerProc(IntPtr context, uint type, IntPtr setting);
    [StructLayout(LayoutKind.Sequential)] struct Subscription { public PowerProc Proc; public IntPtr Context; }
    [StructLayout(LayoutKind.Sequential)] struct Box { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll")] static extern IntPtr SetWinEventHook(uint first, uint last, IntPtr module, EventProc proc, uint process, uint thread, uint flags);
    [DllImport("powrprof.dll")] static extern uint PowerSettingRegisterNotification(ref Guid setting, uint flags, ref Subscription wish, out IntPtr handle);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr window, StringBuilder name, int size);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr window, out Box box);
    [DllImport("user32.dll")] static extern int GetSystemMetrics(int what);
    [DllImport("user32.dll")] static extern bool ShowWindowAsync(IntPtr window, int how);
    [DllImport("kernel32.dll")] static extern IntPtr OpenThread(uint rights, bool inherit, uint thread);
    [DllImport("kernel32.dll")] static extern int GetThreadDescription(IntPtr thread, out IntPtr text);
    [DllImport("kernel32.dll")] static extern IntPtr LocalFree(IntPtr text);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr handle);
    [DllImport("kernel32.dll")] static extern long GetTickCount64();
  }

  // Which apps use the microphone or the camera. Windows writes that down for its own privacy settings: when each
  // app began, and when it stopped, which is 0 for as long as it did not.
  public static class InUse {
    const string Store = @"Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\";

    public static void Watch() {
      foreach (string kind in new string[] { "microphone", "webcam" }) {
        string what = kind;
        Thread thread = new Thread(delegate() { Follow(what); });
        thread.IsBackground = true;
        thread.Start();
      }
    }
    static void Follow(string kind) {
      using (RegistryKey store = Registry.CurrentUser.OpenSubKey(Store + kind)) {
        if (store == null) return;
        AutoResetEvent changed = new AutoResetEvent(false);
        bool waiting = false;
        string said = "";
        while (true) {
          if (!waiting) waiting = RegNotifyChangeKeyValue(store.Handle, true, 5, changed.SafeWaitHandle, true) == 0;
          string now = String.Join("|", Users(store).ToArray());
          if (now != said) Shell.Tell("using " + kind + " " + now);
          said = now;
          // An app that crashes does not write that it stopped, so while one is busy this also looks by itself
          if (changed.WaitOne(now != "" || !waiting ? 5000 : Timeout.Infinite)) waiting = false;
        }
      }
    }
    static List<string> Users(RegistryKey store) {
      try { return Read(store); } catch (Exception) { return new List<string>(); }     // an entry that goes while we read
    }
    static List<string> Read(RegistryKey store) {
      List<string> names = new List<string>();
      DateTime boot = DateTime.UtcNow - TimeSpan.FromMilliseconds(GetTickCount64());
      Collect(store, false, boot, names);
      using (RegistryKey programs = store.OpenSubKey("NonPackaged")) {
        if (programs != null) Collect(programs, true, boot, names);
      }
      return names;
    }
    static void Collect(RegistryKey list, bool programs, DateTime boot, List<string> names) {
      foreach (string app in list.GetSubKeyNames()) {
        using (RegistryKey key = list.OpenSubKey(app)) {
          if (key == null || !Busy(key.GetValue("LastUsedTimeStart"), key.GetValue("LastUsedTimeStop"), boot)) continue;
          string name = programs ? Program(app.Replace('#', '\\')) : Package(app);
          if (name != "" && !names.Contains(name)) names.Add(name);
        }
      }
    }
    // What was still open when the PC went down does not count.
    public static bool Busy(object start, object stop, DateTime boot) {
      return start is long && stop is long && (long)stop == 0 && (long)start > boot.ToFileTimeUtc();
    }
    // "" when it does not run any more
    static string Program(string file) {
      string name = Path.GetFileNameWithoutExtension(file);
      Process[] running = Process.GetProcessesByName(name);
      foreach (Process process in running) process.Dispose();
      if (running.Length == 0) return "";
      try {
        string described = FileVersionInfo.GetVersionInfo(file).FileDescription;
        return String.IsNullOrWhiteSpace(described) ? name : described.Trim().Replace("|", " ");
      } catch (Exception) { return name; }           // not ours to look at
    }
    // SpotifyAB.SpotifyMusic_zpdnekdrzrea0 is Spotify Music
    public static string Package(string family) {
      string name = family.Split('_')[0];
      return Regex.Replace(name.Substring(name.LastIndexOf('.') + 1), "(?<=[a-z])(?=[A-Z])", " ");
    }
    [DllImport("advapi32.dll")] static extern int RegNotifyChangeKeyValue(Microsoft.Win32.SafeHandles.SafeRegistryHandle key, bool deep, int what, Microsoft.Win32.SafeHandles.SafeWaitHandle changed, bool later);
    [DllImport("kernel32.dll")] static extern long GetTickCount64();
  }

  static class Tasks {
    // Windows itself lives in these; ending them takes much more than one window along.
    static readonly string[] Never = { "explorer", "ApplicationFrameHost", "dwm", "csrss", "winlogon", "waku" };
    public static int End(IntPtr window) {
      int id;
      GetWindowThreadProcessId(window, out id);
      if (id == 0) return 1;
      using (Process process = Process.GetProcessById(id)) {
        if (Array.Exists(Never, delegate(string name) { return name.Equals(process.ProcessName, StringComparison.OrdinalIgnoreCase); })) return 1;
      }
      ProcessStartInfo kill = new ProcessStartInfo("taskkill.exe", "/F /T /PID " + id);
      kill.UseShellExecute = false;
      kill.CreateNoWindow = true;
      using (Process process = Process.Start(kill)) { process.WaitForExit(); return process.ExitCode; }
    }
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out int process);
  }
}
