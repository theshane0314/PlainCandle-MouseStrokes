Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$cs = @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class N {
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int X, int Y);
    [DllImport("user32.dll")] public static extern bool GetCursorPos(out POINT p);
    [DllImport("user32.dll")] public static extern void mouse_event(uint f, int dx, int dy, uint d, UIntPtr e);
    [DllImport("user32.dll")] public static extern IntPtr SetWindowsHookEx(int id, HookProc p, IntPtr m, uint t);
    [DllImport("user32.dll")] public static extern bool UnhookWindowsHookEx(IntPtr h);
    [DllImport("user32.dll")] public static extern IntPtr CallNextHookEx(IntPtr h, int n, IntPtr w, IntPtr l);
    [DllImport("kernel32.dll", CharSet=CharSet.Auto)] public static extern IntPtr GetModuleHandle(string n);
    public delegate IntPtr HookProc(int n, IntPtr w, IntPtr l);
    [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X; public int Y; }
    public static HashSet<int> Suppress = new HashSet<int>();
    public static HashSet<int> Down = new HashSet<int>();
    public static Queue<int> Events = new Queue<int>();
    public static bool Active = false;
    public static int Toggle = 0x77; // F8
    public static IntPtr Hook = IntPtr.Zero;
    public static HookProc Proc = Cb;
    public static void Install() {
        if (Hook != IntPtr.Zero) return;
        Hook = SetWindowsHookEx(13, Proc, GetModuleHandle(null), 0);
    }
    public static void Remove() {
        if (Hook == IntPtr.Zero) return;
        UnhookWindowsHookEx(Hook);
        Hook = IntPtr.Zero;
        Down.Clear();
    }
    private static IntPtr Cb(int nCode, IntPtr w, IntPtr l) {
        if (nCode >= 0) {
            int vk = Marshal.ReadInt32(l);
            int m = w.ToInt32();
            bool d = (m == 0x100 || m == 0x104);
            bool u = (m == 0x101 || m == 0x105);
            if (vk == Toggle && d) {
                Active = !Active;
                Down.Clear();
                return (IntPtr)1;
            }
            if (Active && Suppress.Contains(vk)) {
                if (d) {
                    if (!Down.Contains(vk)) Events.Enqueue(vk);
                    Down.Add(vk);
                } else if (u) {
                    Down.Remove(vk);
                    Events.Enqueue(-vk);
                }
                return (IntPtr)1;
            }
        }
        return CallNextHookEx(Hook, nCode, w, l);
    }
}
'@
Add-Type -TypeDefinition $cs

$ACTIONS = @('Move Up','Move Down','Move Left','Move Right','Left Click','Right Click')

$bg      = [Drawing.Color]::FromArgb(28, 28, 32)
$panel   = [Drawing.Color]::FromArgb(40, 40, 46)
$row     = [Drawing.Color]::FromArgb(48, 48, 54)
$fg      = [Drawing.Color]::FromArgb(235, 235, 240)
$muted   = [Drawing.Color]::FromArgb(160, 160, 170)
$accent  = [Drawing.Color]::FromArgb(240, 180, 70)
$goCol   = [Drawing.Color]::FromArgb(70, 170, 95)
$stopCol = [Drawing.Color]::FromArgb(200, 75, 75)
$delCol  = [Drawing.Color]::FromArgb(110, 60, 60)

$fontH    = New-Object Drawing.Font("Segoe UI Semibold", 14)
$fontLbl  = New-Object Drawing.Font("Segoe UI", 10)
$fontMono = New-Object Drawing.Font("Consolas", 11)
$fontBtn  = New-Object Drawing.Font("Segoe UI Semibold", 12)
$fontTip  = New-Object Drawing.Font("Segoe UI", 8.5)
$fontStat = New-Object Drawing.Font("Segoe UI Semibold", 11)

$form = New-Object Windows.Forms.Form
$form.Text = "PlainCandle MouseStrokes"
$form.ClientSize = New-Object Drawing.Size(540, 640)
$form.MinimumSize = New-Object Drawing.Size(480, 540)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'Sizable'
$form.MaximizeBox = $true
$form.BackColor = $bg
$form.ForeColor = $fg
$form.TopMost = $true

$title = New-Object Windows.Forms.Label
$title.Text = "PlainCandle MouseStrokes"
$title.Font = $fontH
$title.ForeColor = $accent
$title.AutoSize = $true
$title.Location = New-Object Drawing.Point(18, 14)
$form.Controls.Add($title)

$sub = New-Object Windows.Forms.Label
$sub.Text = "Map any letter or digit to a mouse action. Add as many as you want."
$sub.Font = $fontTip
$sub.ForeColor = $muted
$sub.AutoSize = $true
$sub.Location = New-Object Drawing.Point(20, 44)
$form.Controls.Add($sub)

$settingsBox = New-Object Windows.Forms.GroupBox
$settingsBox.Text = "  Settings  "
$settingsBox.Font = $fontLbl
$settingsBox.ForeColor = $fg
$settingsBox.Location = New-Object Drawing.Point(15, 70)
$settingsBox.Size = New-Object Drawing.Size(510, 70)
$settingsBox.Anchor = 'Top,Left,Right'
$form.Controls.Add($settingsBox)

$stepLbl = New-Object Windows.Forms.Label
$stepLbl.Text = "Pixels per step:"
$stepLbl.Font = $fontLbl
$stepLbl.ForeColor = $fg
$stepLbl.AutoSize = $true
$stepLbl.Location = New-Object Drawing.Point(15, 30)
$settingsBox.Controls.Add($stepLbl)

$stepBox = New-Object Windows.Forms.NumericUpDown
$stepBox.Location = New-Object Drawing.Point(120, 28)
$stepBox.Size = New-Object Drawing.Size(60, 24)
$stepBox.Minimum = 1; $stepBox.Maximum = 500; $stepBox.Value = 10
$stepBox.Font = $fontLbl
$settingsBox.Controls.Add($stepBox)

$tickLbl = New-Object Windows.Forms.Label
$tickLbl.Text = "Update every (ms):"
$tickLbl.Font = $fontLbl
$tickLbl.ForeColor = $fg
$tickLbl.AutoSize = $true
$tickLbl.Location = New-Object Drawing.Point(220, 30)
$settingsBox.Controls.Add($tickLbl)

$tickBox = New-Object Windows.Forms.NumericUpDown
$tickBox.Location = New-Object Drawing.Point(345, 28)
$tickBox.Size = New-Object Drawing.Size(60, 24)
$tickBox.Minimum = 5; $tickBox.Maximum = 200; $tickBox.Value = 16
$tickBox.Font = $fontLbl
$settingsBox.Controls.Add($tickBox)

$bindBox = New-Object Windows.Forms.GroupBox
$bindBox.Text = "  Action list  "
$bindBox.Font = $fontLbl
$bindBox.ForeColor = $fg
$bindBox.Location = New-Object Drawing.Point(15, 150)
$bindBox.Size = New-Object Drawing.Size(510, 340)
$bindBox.Anchor = 'Top,Bottom,Left,Right'
$form.Controls.Add($bindBox)

$list = New-Object Windows.Forms.FlowLayoutPanel
$list.Location = New-Object Drawing.Point(10, 25)
$list.Size = New-Object Drawing.Size(490, 265)
$list.Anchor = 'Top,Bottom,Left,Right'
$list.AutoScroll = $true
$list.FlowDirection = 'TopDown'
$list.WrapContents = $false
$list.BackColor = $panel
$list.BorderStyle = 'FixedSingle'
$bindBox.Controls.Add($list)

$addBtn = New-Object Windows.Forms.Button
$addBtn.Text = "+ Add action"
$addBtn.Font = $fontLbl
$addBtn.Location = New-Object Drawing.Point(10, 298)
$addBtn.Size = New-Object Drawing.Size(140, 30)
$addBtn.Anchor = 'Bottom,Left'
$addBtn.FlatStyle = 'Flat'
$addBtn.FlatAppearance.BorderSize = 0
$addBtn.BackColor = $accent
$addBtn.ForeColor = [Drawing.Color]::Black
$bindBox.Controls.Add($addBtn)

$colHdr = New-Object Windows.Forms.Label
$colHdr.Text = "(Action type)              (Key)"
$colHdr.Font = $fontTip
$colHdr.ForeColor = $muted
$colHdr.AutoSize = $true
$colHdr.Location = New-Object Drawing.Point(160, 305)
$colHdr.Anchor = 'Bottom,Left'
$bindBox.Controls.Add($colHdr)

$tip = New-Object Windows.Forms.Label
$tip.Text = "Tip: same action can be bound to many keys. F8 toggles Start/Stop globally."
$tip.Font = $fontTip
$tip.ForeColor = $muted
$tip.Location = New-Object Drawing.Point(20, 495)
$tip.Size = New-Object Drawing.Size(505, 20)
$tip.Anchor = 'Bottom,Left,Right'
$form.Controls.Add($tip)

$status = New-Object Windows.Forms.Label
$status.Text = "STOPPED"
$status.Font = $fontStat
$status.ForeColor = $stopCol
$status.TextAlign = 'MiddleCenter'
$status.Location = New-Object Drawing.Point(15, 520)
$status.Size = New-Object Drawing.Size(510, 28)
$status.Anchor = 'Bottom,Left,Right'
$form.Controls.Add($status)

$btn = New-Object Windows.Forms.Button
$btn.Location = New-Object Drawing.Point(15, 555)
$btn.Size = New-Object Drawing.Size(510, 50)
$btn.Anchor = 'Bottom,Left,Right'
$btn.Text = "START   (or press F8)"
$btn.Font = $fontBtn
$btn.FlatStyle = 'Flat'
$btn.FlatAppearance.BorderSize = 0
$btn.BackColor = $goCol
$btn.ForeColor = [Drawing.Color]::White
$form.Controls.Add($btn)

$script:map = @{}
$script:rows = New-Object System.Collections.ArrayList

function Parse-Key($s) {
    foreach ($c in $s.ToUpper().ToCharArray()) {
        $i = [int]$c
        if (($i -ge 65 -and $i -le 90) -or ($i -ge 48 -and $i -le 57)) { return $i }
    }
    return 0
}

function Rebuild-Map {
    $script:map = @{}
    [N]::Suppress.Clear()
    foreach ($r in $script:rows) {
        $vk = Parse-Key $r.Key.Text
        if ($vk -eq 0) { continue }
        $act = [string]$r.Combo.SelectedItem
        if (-not $act) { continue }
        $script:map[$vk] = $act
        [void][N]::Suppress.Add($vk)
    }
}

function Add-Row($defaultAction, $defaultKey) {
    $rp = New-Object Windows.Forms.Panel
    $rp.Height = 36
    $rp.BackColor = $row
    $rp.Margin = New-Object Windows.Forms.Padding(4)

    $combo = New-Object Windows.Forms.ComboBox
    $combo.Location = New-Object Drawing.Point(8, 6)
    $combo.Size = New-Object Drawing.Size(160, 24)
    $combo.Font = $fontLbl
    $combo.DropDownStyle = 'DropDownList'
    foreach ($a in $ACTIONS) { [void]$combo.Items.Add($a) }
    if ($defaultAction -and $ACTIONS -contains $defaultAction) { $combo.SelectedItem = $defaultAction } else { $combo.SelectedIndex = 0 }
    $rp.Controls.Add($combo)

    $keyTb = New-Object Windows.Forms.TextBox
    $keyTb.Location = New-Object Drawing.Point(180, 6)
    $keyTb.Size = New-Object Drawing.Size(60, 24)
    $keyTb.Font = $fontMono
    $keyTb.Text = $defaultKey
    $keyTb.BackColor = $panel
    $keyTb.ForeColor = $fg
    $keyTb.BorderStyle = 'FixedSingle'
    $keyTb.TextAlign = 'Center'
    $keyTb.CharacterCasing = 'Upper'
    $keyTb.MaxLength = 1
    $rp.Controls.Add($keyTb)

    $hintLbl = New-Object Windows.Forms.Label
    $hintLbl.Font = $fontTip
    $hintLbl.ForeColor = $muted
    $hintLbl.Location = New-Object Drawing.Point(255, 11)
    $hintLbl.Size = New-Object Drawing.Size(140, 18)
    $hintLbl.Text = "(letter or digit)"
    $rp.Controls.Add($hintLbl)

    $rem = New-Object Windows.Forms.Button
    $rem.Text = "Remove"
    $rem.Font = $fontTip
    $rem.Size = New-Object Drawing.Size(65, 26)
    $rem.Location = New-Object Drawing.Point(400, 5)
    $rem.FlatStyle = 'Flat'
    $rem.FlatAppearance.BorderSize = 0
    $rem.BackColor = $delCol
    $rem.ForeColor = [Drawing.Color]::White
    $rp.Controls.Add($rem)

    $entry = [PSCustomObject]@{ Panel = $rp; Combo = $combo; Key = $keyTb; Remove = $rem }
    [void]$script:rows.Add($entry)

    $rem.Add_Click({
        $list.Controls.Remove($rp)
        $script:rows.Remove($entry)
        if ([N]::Active) { Rebuild-Map }
    }.GetNewClosure())

    $combo.Add_SelectedIndexChanged({ if ([N]::Active) { Rebuild-Map } }.GetNewClosure())
    $keyTb.Add_TextChanged({ if ([N]::Active) { Rebuild-Map } }.GetNewClosure())

    $list.Controls.Add($rp)
    Resize-Rows
}

function Resize-Rows {
    $w = $list.ClientSize.Width - 8
    if ($w -lt 300) { $w = 300 }
    foreach ($r in $script:rows) {
        $r.Panel.Width = $w
        $r.Remove.Left = $w - 70
    }
}

$defaults = @(
    @('Move Up','Q'),
    @('Move Down','W'),
    @('Move Left','E'),
    @('Move Right','R')
)
foreach ($d in $defaults) { Add-Row $d[0] $d[1] }

$addBtn.Add_Click({ Add-Row 'Move Up' '' })

$list.Add_Resize({ Resize-Rows })

$timer = New-Object Windows.Forms.Timer
$timer.Interval = 16

$timer.Add_Tick({
    while ([N]::Events.Count -gt 0) {
        $ev = [N]::Events.Dequeue()
        $isDown = $ev -gt 0
        $vk = [Math]::Abs($ev)
        if (-not $script:map.ContainsKey($vk)) { continue }
        $act = $script:map[$vk]
        if ($act -eq 'Left Click') {
            if ($isDown) { [N]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero) }
            else         { [N]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero) }
        } elseif ($act -eq 'Right Click') {
            if ($isDown) { [N]::mouse_event(0x0008, 0, 0, 0, [UIntPtr]::Zero) }
            else         { [N]::mouse_event(0x0010, 0, 0, 0, [UIntPtr]::Zero) }
        }
    }

    $dx = 0; $dy = 0
    $step = [int]$stepBox.Value
    $heldSnapshot = @([N]::Down)
    foreach ($vk in $heldSnapshot) {
        if (-not $script:map.ContainsKey($vk)) { continue }
        switch ($script:map[$vk]) {
            'Move Up'    { $dy -= $step }
            'Move Down'  { $dy += $step }
            'Move Left'  { $dx -= $step }
            'Move Right' { $dx += $step }
        }
    }
    if ($dx -ne 0 -or $dy -ne 0) {
        $p = New-Object 'N+POINT'
        [void][N]::GetCursorPos([ref]$p)
        [void][N]::SetCursorPos($p.X + $dx, $p.Y + $dy)
    }

    if ([N]::Active) {
        if ($btn.Text -ne "STOP   (or press F8)") {
            $btn.Text = "STOP   (or press F8)"
            $btn.BackColor = $stopCol
            $status.Text = "RUNNING - keys are being intercepted"
            $status.ForeColor = $goCol
        }
    } else {
        if ($btn.Text -ne "START   (or press F8)") {
            $btn.Text = "START   (or press F8)"
            $btn.BackColor = $goCol
            $status.Text = "STOPPED"
            $status.ForeColor = $stopCol
        }
    }
})

$btn.Add_Click({
    if (-not [N]::Active) {
        Rebuild-Map
        $timer.Interval = [int]$tickBox.Value
        [N]::Active = $true
    } else {
        [N]::Active = $false
        [N]::Down.Clear()
    }
})

$tray = New-Object Windows.Forms.NotifyIcon
$tray.Icon = [System.Drawing.SystemIcons]::Application
$tray.Text = "PlainCandle MouseStrokes (stopped)"
$tray.Visible = $true

$menu = New-Object Windows.Forms.ContextMenuStrip
$miToggle = $menu.Items.Add("Start / Stop  (F8)")
$miShow   = $menu.Items.Add("Show window")
[void]$menu.Items.Add("-")
$miExit   = $menu.Items.Add("Exit")
$tray.ContextMenuStrip = $menu

$miToggle.add_Click({
    if (-not [N]::Active) { Rebuild-Map; $timer.Interval = [int]$tickBox.Value; [N]::Active = $true }
    else { [N]::Active = $false; [N]::Down.Clear() }
})
$miShow.add_Click({ $form.Show(); $form.WindowState = 'Normal'; $form.Activate() })
$miExit.add_Click({ $script:reallyExit = $true; $form.Close() })

$tray.add_DoubleClick({ $form.Show(); $form.WindowState = 'Normal'; $form.Activate() })

$form.Add_Resize({
    if ($form.WindowState -eq 'Minimized') {
        $form.Hide()
        $tray.ShowBalloonTip(1500, "PlainCandle MouseStrokes", "Still running in the tray. F8 toggles.", 'Info')
    }
})

$trayTimer = New-Object Windows.Forms.Timer
$trayTimer.Interval = 500
$trayTimer.Add_Tick({
    if ([N]::Active) { $tray.Text = "PlainCandle MouseStrokes (RUNNING)" }
    else { $tray.Text = "PlainCandle MouseStrokes (stopped)" }
})
$trayTimer.Start()

$form.Add_Shown({
    [N]::Install()
    $timer.Interval = [int]$tickBox.Value
    $timer.Start()
    Resize-Rows
})

$script:reallyExit = $false
$form.Add_FormClosing({
    param($s, $e)
    if (-not $script:reallyExit) {
        $e.Cancel = $true
        $form.Hide()
        $tray.ShowBalloonTip(1500, "PlainCandle MouseStrokes", "Minimized to tray. Right-click the tray icon to exit.", 'Info')
        return
    }
    [N]::Active = $false
    $timer.Stop()
    $trayTimer.Stop()
    [N]::Remove()
    $tray.Visible = $false
    $tray.Dispose()
})

[void][Windows.Forms.Application]::Run($form)
