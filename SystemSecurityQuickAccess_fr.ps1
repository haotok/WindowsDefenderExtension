# Outil d'accès rapide pour les paramètres de sécurité Windows
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$form = New-Object System.Windows.Forms.Form
$form.Text = "Sécurité du système : actions rapides"
$form.StartPosition = 'CenterScreen'
$form.MinimumSize = New-Object System.Drawing.Size(640, 360)
$form.Icon = [System.Drawing.SystemIcons]::Shield
$form.AutoScaleMode = 'Font'
$form.Font = New-Object System.Drawing.Font('Segoe UI', 10)
$form.KeyPreview = $true
$form.BackColor = [System.Drawing.Color]::FromArgb(245, 245, 248)

$toolTip = New-Object System.Windows.Forms.ToolTip
$toolTip.IsBalloon = $true
$toolTip.InitialDelay = 200
$toolTip.ReshowDelay = 100
$toolTip.AutoPopDelay = 10000

$mainLayout = New-Object System.Windows.Forms.TableLayoutPanel
$mainLayout.Dock = 'Fill'
$mainLayout.Padding = New-Object System.Windows.Forms.Padding(16)
$mainLayout.ColumnCount = 1
$mainLayout.RowCount = 3
$mainLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::AutoSize)))
$mainLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 100)))
$mainLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::AutoSize)))
$form.Controls.Add($mainLayout)

$headerLabel = New-Object System.Windows.Forms.Label
$headerLabel.Text = "Que souhaitez-vous réparer ou configurer ?"
$headerLabel.Dock = 'Top'
$headerLabel.AutoSize = $true
$headerLabel.Margin = New-Object System.Windows.Forms.Padding(0, 0, 0, 12)
$headerLabel.Font = New-Object System.Drawing.Font($form.Font.FontFamily, 12, [System.Drawing.FontStyle]::Bold)
$mainLayout.Controls.Add($headerLabel, 0, 0)

$buttonPanel = New-Object System.Windows.Forms.FlowLayoutPanel
$buttonPanel.Dock = 'Fill'
$buttonPanel.FlowDirection = [System.Windows.Forms.FlowDirection]::LeftToRight
$buttonPanel.WrapContents = $true
$buttonPanel.AutoScroll = $true
$buttonPanel.Padding = New-Object System.Windows.Forms.Padding(0)
$buttonPanel.Margin = New-Object System.Windows.Forms.Padding(0)
$mainLayout.Controls.Add($buttonPanel, 0, 1)

$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.Dock = 'Bottom'
$statusLabel.AutoSize = $true
$statusLabel.Margin = New-Object System.Windows.Forms.Padding(0, 12, 0, 0)
$statusLabel.ForeColor = [System.Drawing.Color]::FromArgb(64, 64, 64)
$statusLabel.Text = "Prêt."
$mainLayout.Controls.Add($statusLabel, 0, 2)

$launchItems = @(
    [PSCustomObject]@{
        Text = "Ouvrir Windows Update"
        Description = "Accède directement aux mises à jour Windows pour vérifier les mises à jour disponibles."
        FilePath = "ms-settings:windowsupdate"
        Arguments = $null
        Verb = $null
    }
    [PSCustomObject]@{
        Text = "Ouvrir le pare-feu Windows Defender"
        Description = "Permet de consulter et d'ajuster les règles du pare-feu Windows Defender."
        FilePath = "control.exe"
        Arguments = "firewall.cpl"
        Verb = $null
    }
    [PSCustomObject]@{
        Text = "Ouvrir Windows Defender"
        Description = "Ouvre les paramètres de Sécurité Windows pour vérifier la protection antivirus."
        FilePath = "ms-settings:windowsdefender"
        Arguments = $null
        Verb = $null
    }
    [PSCustomObject]@{
        Text = "Gestion des utilisateurs du PC"
        Description = "Ouvre la gestion avancée des comptes utilisateurs (netplwiz)."
        FilePath = "control.exe"
        Arguments = "userpasswords2"
        Verb = "runAs"
    }
    [PSCustomObject]@{
        Text = "Gestion de l'ordinateur"
        Description = "Ouvre la console de gestion de l'ordinateur (MMC)."
        FilePath = "compmgmt.msc"
        Arguments = $null
        Verb = "runAs"
    }
    [PSCustomObject]@{
        Text = "Paramètres du contrôle des utilisateurs"
        Description = "Accède aux paramètres du contrôle de compte utilisateur (UAC)."
        FilePath = "UserAccountControlSettings.exe"
        Arguments = $null
        Verb = $null
    }
    [PSCustomObject]@{
        Text = "Paramètres de BitLocker"
        Description = "Ouvre le panneau de configuration de BitLocker."
        FilePath = "control.exe"
        Arguments = "BitLockerDriveEncryption"
        Verb = $null
    }
)

function New-LaunchButton {
    param(
        [Parameter(Mandatory)] [pscustomobject] $Action,
        [Parameter(Mandatory)] [System.Windows.Forms.ToolTip] $ToolTip,
        [Parameter(Mandatory)] [System.Windows.Forms.Label] $StatusLabel
    )

    $button = New-Object System.Windows.Forms.Button
    $button.Text = $Action.Text
    $button.AutoSize = $true
    $button.AutoSizeMode = 'GrowAndShrink'
    $button.Width = 240
    $button.Height = 60
    $button.Margin = New-Object System.Windows.Forms.Padding(8)
    $button.Padding = New-Object System.Windows.Forms.Padding(8)
    $button.FlatStyle = 'System'
    $button.Tag = $Action

    $ToolTip.SetToolTip($button, $Action.Description)

    $button.Add_Click({
        $sender = $args[0]
        $currentAction = [PSCustomObject]$sender.Tag
        try {
            $startInfo = New-Object System.Diagnostics.ProcessStartInfo
            $startInfo.FileName = $currentAction.FilePath
            if ($currentAction.Arguments) {
                $startInfo.Arguments = $currentAction.Arguments
            }
            if ($currentAction.Verb) {
                $startInfo.Verb = $currentAction.Verb
            }
            $startInfo.UseShellExecute = $true

            [System.Diagnostics.Process]::Start($startInfo) | Out-Null
            $StatusLabel.Text = "Dernière action : $($currentAction.Text)"
            $StatusLabel.ForeColor = [System.Drawing.Color]::FromArgb(0, 120, 212)
        }
        catch {
            $message = "Impossible d'ouvrir l'élément `"$($currentAction.Text)`". Détails : $($_.Exception.Message)"
            [System.Windows.Forms.MessageBox]::Show($message, "Erreur d'ouverture", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
            $StatusLabel.Text = "Erreur lors de l'ouverture de : $($currentAction.Text)"
            $StatusLabel.ForeColor = [System.Drawing.Color]::DarkRed
        }
    })

    return $button
}

foreach ($action in $launchItems) {
    $buttonPanel.Controls.Add((New-LaunchButton -Action $action -ToolTip $toolTip -StatusLabel $statusLabel))
}

$form.Add_KeyDown({
    if ($_.KeyCode -eq [System.Windows.Forms.Keys]::Escape) {
        $form.Close()
    }
})

[void]$form.ShowDialog()
