# Left-Hand Liberator: floating Ctrl+C / Ctrl+V / Space buttons for Windows
# Top = Ctrl+C, middle = Ctrl+V, bottom = Space, drag = move, right-click = close
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @"
using System;
using System.Drawing;
using System.Runtime.InteropServices;
using System.Windows.Forms;

public static class KeyHelper {
    [DllImport("user32.dll")]
    static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
    const uint KEYUP = 2;
    public static void Press(byte vk, bool ctrl) {
        if (ctrl) keybd_event(0x11, 0, 0, UIntPtr.Zero);      // Ctrl down
        keybd_event(vk, 0, 0, UIntPtr.Zero);                  // key down
        keybd_event(vk, 0, KEYUP, UIntPtr.Zero);              // key up
        if (ctrl) keybd_event(0x11, 0, KEYUP, UIntPtr.Zero);  // Ctrl up
    }
}

public class KeyButton : Label {
    public byte Vk;
    public bool Ctrl;
    public string Caption;
    public string DoneText;
}

public class CopyPasteForm : Form {
    [DllImport("gdi32.dll")]
    static extern IntPtr CreateRoundRectRgn(int l, int t, int r, int b, int w, int h);

    const int WS_EX_NOACTIVATE = 0x08000000;
    const int WS_EX_TOOLWINDOW = 0x00000080;
    const int WS_EX_TOPMOST    = 0x00000008;
    const int WM_MOUSEACTIVATE = 0x0021;
    const int MA_NOACTIVATE    = 3;

    static readonly Color Normal  = Color.FromArgb(45, 45, 48);
    static readonly Color Pressed = Color.FromArgb(80, 80, 85);
    static readonly Color Done    = Color.FromArgb(46, 140, 87);
    static readonly Color Divider = Color.FromArgb(90, 90, 95);

    const int BtnW = 110, BtnH = 48;

    KeyButton activeBtn;
    Point downPt, formStart;
    bool mouseDown, dragging;

    // Never take focus away from the window you are copying from / pasting into
    protected override CreateParams CreateParams {
        get {
            CreateParams cp = base.CreateParams;
            cp.ExStyle |= WS_EX_NOACTIVATE | WS_EX_TOOLWINDOW | WS_EX_TOPMOST;
            return cp;
        }
    }
    protected override bool ShowWithoutActivation { get { return true; } }
    protected override void WndProc(ref Message m) {
        if (m.Msg == WM_MOUSEACTIVATE) { m.Result = (IntPtr)MA_NOACTIVATE; return; }
        base.WndProc(ref m);
    }

    public CopyPasteForm() {
        FormBorderStyle = FormBorderStyle.None;
        StartPosition = FormStartPosition.Manual;
        ShowInTaskbar = false;
        TopMost = true;
        Size = new Size(BtnW, BtnH * 3 + 2);
        Rectangle wa = Screen.PrimaryScreen.WorkingArea;
        Location = new Point(wa.Right - Width - 24, wa.Bottom - Height - 24);
        BackColor = Divider;
        Opacity = 0.9;
        Region = System.Drawing.Region.FromHrgn(CreateRoundRectRgn(0, 0, Width + 1, Height + 1, 18, 18));

        ContextMenuStrip menu = new ContextMenuStrip();
        menu.Items.Add("\u95DC\u9589 Close", null, delegate { Close(); });

        // top: Ctrl+C   middle: Ctrl+V   bottom: Space
        AddButton("Ctrl+C", "\u2713 \u5DF2\u8907\u88FD", 0x43, true,  0,              menu);  // "copied"
        AddButton("Ctrl+V", "\u2713 \u5DF2\u8CBC\u4E0A", 0x56, true,  BtnH + 1,       menu);  // "pasted"
        AddButton("Space",  "\u2713 \u7A7A\u767D",         0x20, false, (BtnH + 1) * 2, menu);  // "space"
    }

    void AddButton(string caption, string doneText, byte vk, bool ctrl, int top, ContextMenuStrip menu) {
        KeyButton b = new KeyButton();
        b.Vk = vk; b.Ctrl = ctrl; b.Caption = caption; b.DoneText = doneText;
        b.SetBounds(0, top, BtnW, BtnH);
        b.TextAlign = ContentAlignment.MiddleCenter;
        b.ForeColor = Color.White;
        b.BackColor = Normal;
        b.Font = new Font("Microsoft JhengHei UI", 12f, FontStyle.Bold);
        b.Text = caption;
        b.Cursor = Cursors.Hand;
        b.ContextMenuStrip = menu;
        b.MouseDown += OnDown;
        b.MouseMove += OnMove;
        b.MouseUp   += OnUp;

        System.Windows.Forms.Timer t = new System.Windows.Forms.Timer();
        t.Interval = 700;
        t.Tick += delegate { t.Stop(); b.Text = b.Caption; b.BackColor = Normal; };
        b.Tag = t;

        Controls.Add(b);
    }

    void OnDown(object s, MouseEventArgs e) {
        if (e.Button != MouseButtons.Left) return;
        activeBtn = (KeyButton)s;
        mouseDown = true; dragging = false;
        downPt = Cursor.Position; formStart = Location;
        activeBtn.BackColor = Pressed;
    }

    void OnMove(object s, MouseEventArgs e) {
        if (!mouseDown) return;
        int dx = Cursor.Position.X - downPt.X, dy = Cursor.Position.Y - downPt.Y;
        if (!dragging && Math.Abs(dx) + Math.Abs(dy) > 5) dragging = true;
        if (dragging) Location = new Point(formStart.X + dx, formStart.Y + dy);
    }

    void OnUp(object s, MouseEventArgs e) {
        if (e.Button != MouseButtons.Left || !mouseDown) return;
        mouseDown = false;
        KeyButton b = activeBtn;
        if (dragging) { b.BackColor = Normal; return; }
        KeyHelper.Press(b.Vk, b.Ctrl);
        b.Text = b.DoneText;
        b.BackColor = Done;
        System.Windows.Forms.Timer t = (System.Windows.Forms.Timer)b.Tag;
        t.Stop(); t.Start();
    }
}
"@

[System.Windows.Forms.Application]::EnableVisualStyles()
[System.Windows.Forms.Application]::Run((New-Object CopyPasteForm))
