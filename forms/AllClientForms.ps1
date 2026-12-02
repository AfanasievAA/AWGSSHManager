#requires -Version 7.5
#  Version: 0.7

# =============================================================================
#  AddClientForm.ps1 - Dialog for adding a new client
#  Description: Dialog for creating new AmneziaWG clients with options
#               for PSK and expiration time.
# =============================================================================

function Show-AddClientForm {
    param([System.Windows.Forms.Form]$ParentForm)

    # Caller may omit -ParentForm; null owner breaks ShowDialog overload binding
    if (-not $ParentForm) { $ParentForm = $script:MainForm }

    if (-not $script:App.ClientManager) {
        [System.Windows.Forms.MessageBox]::Show(
            (Get-String -Key 'Msg_ConnectFirst'),
            (Get-String -Key 'Msg_Warning'),
            'OK',
            [System.Windows.Forms.MessageBoxIcon]::Warning)
        return
    }

    $dialog = [System.Windows.Forms.Form]::new()
    $dialog.Text = Get-String -Key 'AddClient_Title'
    $dialog.Size = [System.Drawing.Size]::new(440, 380)
    $dialog.StartPosition = 'CenterParent'
    $dialog.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $dialog.MaximizeBox = $false
    $dialog.MinimizeBox = $false
    $dialog.Font = [System.Drawing.Font]::new('Segoe UI', 9)

    # === Main group ===
    $grpMain = [System.Windows.Forms.GroupBox]::new()
    $grpMain.Text = Get-String -Key 'AddClient_Title'
    $grpMain.Location = [System.Drawing.Point]::new(15, 15)
    $grpMain.Size = [System.Drawing.Size]::new(395, 80)
    $dialog.Controls.Add($grpMain)

    $lblName = [System.Windows.Forms.Label]::new()
    $lblName.Text = Get-String -Key 'AddClient_Name'
    $lblName.Location = [System.Drawing.Point]::new(15, 30)
    $lblName.AutoSize = $true
    $grpMain.Controls.Add($lblName)

    $txtName = [System.Windows.Forms.TextBox]::new()
    $txtName.Location = [System.Drawing.Point]::new(120, 27)
    $txtName.Size = [System.Drawing.Size]::new(250, 23)
    $grpMain.Controls.Add($txtName)

    $lblNameHint = [System.Windows.Forms.Label]::new()
    $lblNameHint.Text = Get-String -Key 'AddClient_NameHint'
    $lblNameHint.Location = [System.Drawing.Point]::new(15, 55)
    $lblNameHint.AutoSize = $true
    $lblNameHint.ForeColor = [System.Drawing.Color]::Gray
    $lblNameHint.Font = [System.Drawing.Font]::new('Segoe UI', 8)
    $grpMain.Controls.Add($lblNameHint)

    # === Options group ===
    $grpOptions = [System.Windows.Forms.GroupBox]::new()
    $grpOptions.Text = Get-String -Key 'AddClient_Options'
    $grpOptions.Location = [System.Drawing.Point]::new(15, 105)
    $grpOptions.Size = [System.Drawing.Size]::new(395, 140)
    $dialog.Controls.Add($grpOptions)

    $chkPSK = [System.Windows.Forms.CheckBox]::new()
    $chkPSK.Text = Get-String -Key 'AddClient_PSK'
    $chkPSK.Location = [System.Drawing.Point]::new(15, 25)
    $chkPSK.AutoSize = $true
    $grpOptions.Controls.Add($chkPSK)

    $chkExpires = [System.Windows.Forms.CheckBox]::new()
    $chkExpires.Text = Get-String -Key 'AddClient_Expires'
    $chkExpires.Location = [System.Drawing.Point]::new(15, 55)
    $chkExpires.AutoSize = $true
    $grpOptions.Controls.Add($chkExpires)

    $lblDuration = [System.Windows.Forms.Label]::new()
    $lblDuration.Text = Get-String -Key 'AddClient_Duration'
    $lblDuration.Location = [System.Drawing.Point]::new(25, 85)
    $lblDuration.AutoSize = $true
    $grpOptions.Controls.Add($lblDuration)

    $numValue = [System.Windows.Forms.NumericUpDown]::new()
    $numValue.Location = [System.Drawing.Point]::new(90, 82)
    $numValue.Size = [System.Drawing.Size]::new(60, 23)
    $numValue.Minimum = 1
    $numValue.Maximum = 999999
    $numValue.Value = 7
    $numValue.Enabled = $false
    $grpOptions.Controls.Add($numValue)

    $cboUnit = [System.Windows.Forms.ComboBox]::new()
    $cboUnit.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $cboUnit.Items.AddRange(@(
            (Get-String -Key 'AddClient_UnitHours'),
            (Get-String -Key 'AddClient_UnitDays'),
            (Get-String -Key 'AddClient_UnitWeeks')
        ))
    $cboUnit.SelectedIndex = 1
    $cboUnit.Location = [System.Drawing.Point]::new(160, 82)
    $cboUnit.Size = [System.Drawing.Size]::new(120, 23)
    $cboUnit.Enabled = $false
    $grpOptions.Controls.Add($cboUnit)

    $chkExpires.Add_CheckedChanged({
            $numValue.Enabled = $chkExpires.Checked
            $cboUnit.Enabled = $chkExpires.Checked
        })

    # === Info panel ===
    $lblInfo = [System.Windows.Forms.Label]::new()
    $lblInfo.Text = Get-String -Key 'AddClient_Info'
    $lblInfo.Location = [System.Drawing.Point]::new(15, 250)
    $lblInfo.Size = [System.Drawing.Size]::new(395, 30)
    $lblInfo.ForeColor = [System.Drawing.Color]::Gray
    $lblInfo.Font = [System.Drawing.Font]::new('Segoe UI', 8)
    $dialog.Controls.Add($lblInfo)

    # === Buttons ===
    $btnCreate = [System.Windows.Forms.Button]::new()
    $btnCreate.Text = Get-String -Key 'AddClient_Create'
    $btnCreate.Location = [System.Drawing.Point]::new(195, 295)
    $btnCreate.Size = [System.Drawing.Size]::new(100, 32)
    $btnCreate.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnCreate.Enabled = $false
    $dialog.Controls.Add($btnCreate)

    $btnCancel = [System.Windows.Forms.Button]::new()
    $btnCancel.Text = Get-String -Key 'AddClient_Cancel'
    $btnCancel.Location = [System.Drawing.Point]::new(305, 295)
    $btnCancel.Size = [System.Drawing.Size]::new(85, 32)
    $btnCancel.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnCancel.Add_Click({ $dialog.Close() })
    $dialog.Controls.Add($btnCancel)

    # === Validation ===
    $txtName.Add_TextChanged({
            $valid = $txtName.Text -match '^[a-zA-Z0-9_-]*$'
            $btnCreate.Enabled = $valid -and $txtName.Text.Length -gt 0 -and $txtName.Text.Length -le 32

            if (-not $valid -and $txtName.Text.Length -gt 0) {
                $lblNameHint.ForeColor = [System.Drawing.Color]::Red
                $lblNameHint.Text = Get-String -Key 'AddClient_NameInvalid'
            } else {
                $lblNameHint.ForeColor = [System.Drawing.Color]::Gray
                $lblNameHint.Text = Get-String -Key 'AddClient_NameHint'
            }
        })

    # === Create handler ===
    $btnCreate.Add_Click({
            $clientName = $txtName.Text.Trim()

            if ([string]::IsNullOrWhiteSpace($clientName)) {
                [System.Windows.Forms.MessageBox]::Show(
                    (Get-String -Key 'AddClient_NameRequired'),
                    (Get-String -Key 'Msg_Error'),
                    'OK',
                    [System.Windows.Forms.MessageBoxIcon]::Error)
                return
            }

            if ($clientName -notmatch '^[a-zA-Z0-9_-]+$') {
                [System.Windows.Forms.MessageBox]::Show(
                    (Get-String -Key 'AddClient_InvalidChars'),
                    (Get-String -Key 'Msg_Error'),
                    'OK',
                    [System.Windows.Forms.MessageBoxIcon]::Error)
                return
            }

            $expires = $null
            if ($chkExpires.Checked) {
                $unitLetter = switch ($cboUnit.SelectedIndex) {
                    0 { 'h' }
                    1 { 'd' }
                    2 { 'w' }
                }
                $expires = "$([int]$numValue.Value)$unitLetter"
            }

            $btnCreate.Enabled = $false
            $btnCreate.Text = Get-String -Key 'AddClient_Creating'
            [System.Windows.Forms.Application]::DoEvents()

            try {
                $cm = $script:App.ClientManager
                $usePSK = [bool]$chkPSK.Checked
                $result = $cm.AddClient($clientName, $expires, $usePSK)

                if ($result -and (Get-AWGConfigProperty -Object $result -Name 'ok')) {
                    # Support both array 'results' and flat object responses
                    $clientResult = $null
                    if ($result.PSObject.Properties['results']) {
                        $clientResult = @($result.results | Where-Object { $_.name -eq $clientName }) | Select-Object -First 1
                    } else {
                        $clientResult = $result
                    }

                    $report = (Get-String -Key 'AddClient_Created' -Params $clientName) + "`n`n"

                    if ($clientResult -and $clientResult.conf) {
                        $report += (Get-String -Key 'AddClient_ConfigFile') + " $($clientResult.conf)`n"
                    }
                    if ($clientResult.qr) {
                        $report += (Get-String -Key 'AddClient_QRCode') + " $($clientResult.qr)`n"
                    }
                    if ($clientResult.vpnuri) {
                        $report += (Get-String -Key 'AddClient_VpnUri') + " $($clientResult.vpnuri)`n"
                    }
                    if ($clientResult.expires_at) {
                        $expiryDate = [DateTimeOffset]::FromUnixTimeSeconds([long]$clientResult.expires_at).LocalDateTime
                        $report += (Get-String -Key 'AddClient_ExpiresAt') + " $($expiryDate.ToString('dd.MM.yyyy HH:mm'))`n"
                    }

                    [System.Windows.Forms.MessageBox]::Show(
                        $report,
                        (Get-String -Key 'Msg_Info'),
                        'OK',
                        [System.Windows.Forms.MessageBoxIcon]::Information)

                    $dialog.Close()
                    Refresh-ClientsList
                } else {
                    # Failure envelope has no 'results' - read properties safely (StrictMode)
                    $errText = Get-AWGConfigProperty -Object $result -Name 'error'
                    $errorMessage = Get-String -Key 'Error_ServerReturned' -Params $errText

                    $resultsProp = Get-AWGConfigProperty -Object $result -Name 'results'
                    if ($resultsProp) {
                        $failedResult = @($resultsProp) | Where-Object { $_.name -eq $clientName } | Select-Object -First 1
                        if ($failedResult -and (Get-AWGConfigProperty -Object $failedResult -Name 'status') -eq 'exists') {
                            $errorMessage += "`n`n" + (Get-String -Key 'Error_ClientExists' -Params $clientName)
                        }
                    }

                    throw $errorMessage
                }
            } catch {
                [System.Windows.Forms.MessageBox]::Show(
                    (Get-String -Key 'AddClient_Error') + "`n$($_.Exception.Message)",
                    (Get-String -Key 'Msg_Error'),
                    'OK',
                    [System.Windows.Forms.MessageBoxIcon]::Error)
            } finally {
                $btnCreate.Enabled = $true
                $btnCreate.Text = Get-String -Key 'AddClient_Create'
            }
        })

    $dialog.Add_Shown({ $txtName.Focus() })

    $dialog.AcceptButton = $btnCreate
    $dialog.CancelButton = $btnCancel

    $dialog.ShowDialog($ParentForm) | Out-Null
    $dialog.Dispose()
}

# =============================================================================
#  EditClientForm.ps1 - Dialog for editing client parameters
#  Description: Dialog for editing client configuration parameters:
#               DNS, Endpoint, AllowedIPs, PersistentKeepalive.
# =============================================================================
function Show-EditClientForm {
    if ($script:dgvClients.SelectedRows.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show(
            (Get-String -Key 'Msg_SelectClient'),
            (Get-String -Key 'Msg_Warning'),
            'OK',
            [System.Windows.Forms.MessageBoxIcon]::Warning)
        return
    }

    if (-not $script:App.ClientManager) {
        [System.Windows.Forms.MessageBox]::Show(
            (Get-String -Key 'Msg_ConnectFirst'),
            (Get-String -Key 'Msg_Warning'),
            'OK',
            [System.Windows.Forms.MessageBoxIcon]::Warning)
        return
    }

    $clientName = $script:dgvClients.SelectedRows[0].Cells['Name'].Value

    $dialog = [System.Windows.Forms.Form]::new()
    $dialog.Text = Get-String -Key 'EditClient_Title' -Params $clientName
    $dialog.Size = [System.Drawing.Size]::new(500, 515)
    $dialog.StartPosition = 'CenterParent'
    $dialog.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $dialog.MaximizeBox = $false
    $dialog.Font = [System.Drawing.Font]::new('Segoe UI', 9)

    # === Load current config ===
    $currentConfig = $null

    $lblLoading = [System.Windows.Forms.Label]::new()
    $lblLoading.Text = Get-String -Key 'EditClient_Loading'
    $lblLoading.Location = [System.Drawing.Point]::new(15, 15)
    $lblLoading.AutoSize = $true
    $lblLoading.ForeColor = [System.Drawing.Color]::Gray
    $dialog.Controls.Add($lblLoading)
    [System.Windows.Forms.Application]::DoEvents()

    $configLoaded = $false
    try {
        $cm = $script:App.ClientManager
        $currentConfig = $cm.GetClientConfig($clientName)
        $configLoaded = $true
    } catch {
        $currentConfig = $null
    }

    $dialog.Controls.Remove($lblLoading)

    # === Expiration info (display only: expiry lives in its own marker file,
    # managed by the dedicated 'expiry' command - see ExpiryForm.ps1) ===
    $expiryLine = ''
    try {
        $allClients = @($script:App.ClientManager.GetClients())
        $clientInfo = $allClients |
            Where-Object { [string](Get-AWGConfigProperty -Object $_ -Name 'name') -eq $clientName } |
            Select-Object -First 1
        $errProp = if ($clientInfo) { $clientInfo.PSObject.Properties['expires_at_error'] } else { $null }
        if ($errProp -and $errProp.Value) {
            # Non-null expires_at_error: expiry marker exists but cannot be parsed -
            # show the problem instead of a misleading "Permanent"
            $expiryLine = '{0} ⚠ {1}' -f (Get-String -Key 'AddClient_ExpiresAt'), (Get-String -Key 'Expiry_Unreadable')
        } elseif ($clientInfo -and $null -ne $clientInfo.PSObject.Properties['expires_at']) {
            $expiresAt = Get-AWGConfigProperty -Object $clientInfo -Name 'expires_at'
            $expiry = Get-AWGExpiryStatus -ExpiresAt $expiresAt
            if ($expiry['ExpiryDate']) {
                $expiryLine = '{0} {1}  ({2})' -f (Get-String -Key 'AddClient_ExpiresAt'), $expiry['ExpiryDate'].ToString('dd.MM.yyyy HH:mm'), $expiry['Text']
            } else {
                $expiryLine = '{0} {1}' -f (Get-String -Key 'AddClient_ExpiresAt'), $expiry['Text']
            }
        }
    } catch {
        # Expiry display is informational - never block the edit form on it
        $expiryLine = ''
    }

    # === Parse current values ===
    $currentDNS = '1.1.1.1, 1.0.0.1'
    $currentEndpoint = ''
    $currentAllowedIPs = '0.0.0.0/0'
    $currentKeepalive = '25'

    if ($currentConfig) {
        foreach ($line in ($currentConfig -split '\r?\n')) {
            if ($line -match '^\s*DNS\s*=\s*(.+)$') {
                $currentDNS = $Matches[1].Trim()
            } elseif ($line -match '^\s*Endpoint\s*=\s*(.+)$') {
                $currentEndpoint = $Matches[1].Trim()
            } elseif ($line -match '^\s*AllowedIPs\s*=\s*(.+)$') {
                $currentAllowedIPs = $Matches[1].Trim()
            } elseif ($line -match '^\s*PersistentKeepalive\s*=\s*(.+)$') {
                $currentKeepalive = $Matches[1].Trim()
            }
        }
        # Trim all loaded values to prevent false "modified" detection
        $currentDNS = $currentDNS.Trim()
        $currentEndpoint = $currentEndpoint.Trim()
        $currentAllowedIPs = $currentAllowedIPs.Trim()
        $currentKeepalive = $currentKeepalive.Trim()
    }

    # === DNS group ===
    $grpDNS = [System.Windows.Forms.GroupBox]::new()
    $grpDNS.Text = Get-String -Key 'EditClient_DNS'
    $grpDNS.Location = [System.Drawing.Point]::new(15, 15)
    $grpDNS.Size = [System.Drawing.Size]::new(455, 85)
    $dialog.Controls.Add($grpDNS)

    $txtDNS = [System.Windows.Forms.TextBox]::new()
    $txtDNS.Text = $currentDNS
    $txtDNS.Location = [System.Drawing.Point]::new(15, 25)
    $txtDNS.Size = [System.Drawing.Size]::new(425, 23)
    $grpDNS.Controls.Add($txtDNS)

    $lblDNSHint = [System.Windows.Forms.Label]::new()
    $lblDNSHint.Text = Get-String -Key 'EditClient_DNSHint'
    $lblDNSHint.Location = [System.Drawing.Point]::new(15, 55)
    $lblDNSHint.AutoSize = $true
    $lblDNSHint.ForeColor = [System.Drawing.Color]::Gray
    $lblDNSHint.Font = [System.Drawing.Font]::new('Segoe UI', 8)
    $grpDNS.Controls.Add($lblDNSHint)

    # === Endpoint group ===
    $grpEndpoint = [System.Windows.Forms.GroupBox]::new()
    $grpEndpoint.Text = Get-String -Key 'EditClient_Endpoint'
    $grpEndpoint.Location = [System.Drawing.Point]::new(15, 110)
    $grpEndpoint.Size = [System.Drawing.Size]::new(455, 85)
    $dialog.Controls.Add($grpEndpoint)

    $txtEndpoint = [System.Windows.Forms.TextBox]::new()
    $txtEndpoint.Text = $currentEndpoint
    $txtEndpoint.Location = [System.Drawing.Point]::new(15, 25)
    $txtEndpoint.Size = [System.Drawing.Size]::new(425, 23)
    $grpEndpoint.Controls.Add($txtEndpoint)

    $lblEndpointHint = [System.Windows.Forms.Label]::new()
    $lblEndpointHint.Text = Get-String -Key 'EditClient_EndpointHint'
    $lblEndpointHint.Location = [System.Drawing.Point]::new(15, 55)
    $lblEndpointHint.AutoSize = $true
    $lblEndpointHint.ForeColor = [System.Drawing.Color]::Gray
    $lblEndpointHint.Font = [System.Drawing.Font]::new('Segoe UI', 8)
    $grpEndpoint.Controls.Add($lblEndpointHint)

    # === AllowedIPs group ===
    $grpAllowedIPs = [System.Windows.Forms.GroupBox]::new()
    $grpAllowedIPs.Text = Get-String -Key 'EditClient_AllowedIPs'
    $grpAllowedIPs.Location = [System.Drawing.Point]::new(15, 205)
    $grpAllowedIPs.Size = [System.Drawing.Size]::new(455, 110)
    $dialog.Controls.Add($grpAllowedIPs)

    $txtAllowedIPs = [System.Windows.Forms.TextBox]::new()
    $txtAllowedIPs.Text = $currentAllowedIPs
    $txtAllowedIPs.Location = [System.Drawing.Point]::new(15, 25)
    $txtAllowedIPs.Size = [System.Drawing.Size]::new(425, 23)
    $grpAllowedIPs.Controls.Add($txtAllowedIPs)

    $lblPresets = [System.Windows.Forms.Label]::new()
    $lblPresets.Text = Get-String -Key 'EditClient_AllowedPreset'
    $lblPresets.Location = [System.Drawing.Point]::new(15, 55)
    $lblPresets.AutoSize = $true
    $grpAllowedIPs.Controls.Add($lblPresets)

    $btnPresetAll = [System.Windows.Forms.Button]::new()
    $btnPresetAll.Text = Get-String -Key 'EditClient_AllTraffic'
    $btnPresetAll.Location = [System.Drawing.Point]::new(115, 52)
    $btnPresetAll.Size = [System.Drawing.Size]::new(100, 25)
    $btnPresetAll.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnPresetAll.Add_Click({ $txtAllowedIPs.Text = '0.0.0.0/0, ::/0' })
    $grpAllowedIPs.Controls.Add($btnPresetAll)

    $btnPresetPrivate = [System.Windows.Forms.Button]::new()
    $btnPresetPrivate.Text = Get-String -Key 'EditClient_PrivateNetworks'
    $btnPresetPrivate.Location = [System.Drawing.Point]::new(220, 52)
    $btnPresetPrivate.Size = [System.Drawing.Size]::new(125, 25)
    $btnPresetPrivate.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnPresetPrivate.Add_Click({ $txtAllowedIPs.Text = '10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16' })
    $grpAllowedIPs.Controls.Add($btnPresetPrivate)

    $lblIPsHint = [System.Windows.Forms.Label]::new()
    $lblIPsHint.Text = Get-String -Key 'EditClient_AllowedHint'
    $lblIPsHint.Location = [System.Drawing.Point]::new(15, 82)
    $lblIPsHint.AutoSize = $true
    $lblIPsHint.ForeColor = [System.Drawing.Color]::Gray
    $lblIPsHint.Font = [System.Drawing.Font]::new('Segoe UI', 8)
    $grpAllowedIPs.Controls.Add($lblIPsHint)

    # === Keepalive group ===
    $grpKeepalive = [System.Windows.Forms.GroupBox]::new()
    $grpKeepalive.Text = Get-String -Key 'EditClient_Keepalive'
    $grpKeepalive.Location = [System.Drawing.Point]::new(15, 325)
    $grpKeepalive.Size = [System.Drawing.Size]::new(455, 60)
    $dialog.Controls.Add($grpKeepalive)

    $numKeepalive = [System.Windows.Forms.NumericUpDown]::new()
    $kaDigits = ($currentKeepalive -replace '\D', '')
    $numKeepalive.Value = if ($kaDigits) { [int]$kaDigits } else { 25 }
    $numKeepalive.Minimum = 0
    $numKeepalive.Maximum = 65535
    $numKeepalive.Location = [System.Drawing.Point]::new(15, 25)
    $numKeepalive.Size = [System.Drawing.Size]::new(80, 23)
    $grpKeepalive.Controls.Add($numKeepalive)

    $lblKeepaliveHint = [System.Windows.Forms.Label]::new()
    $lblKeepaliveHint.Text = Get-String -Key 'EditClient_KeepaliveHint'
    $lblKeepaliveHint.Location = [System.Drawing.Point]::new(110, 28)
    $lblKeepaliveHint.AutoSize = $true
    $lblKeepaliveHint.ForeColor = [System.Drawing.Color]::Gray
    $lblKeepaliveHint.Font = [System.Drawing.Font]::new('Segoe UI', 8)
    $grpKeepalive.Controls.Add($lblKeepaliveHint)

    # === Expiration (read-only) ===
    $lblExpires = [System.Windows.Forms.Label]::new()
    $lblExpires.Location = [System.Drawing.Point]::new(15, 393)
    $lblExpires.AutoSize = $true
    $lblExpires.ForeColor = [System.Drawing.Color]::DarkSlateGray
    $lblExpires.Font = [System.Drawing.Font]::new('Segoe UI', 8)
    if ($expiryLine) { $lblExpires.Text = $expiryLine }
    $dialog.Controls.Add($lblExpires)

    # === Buttons ===
    $btnSave = [System.Windows.Forms.Button]::new()
    $btnSave.Text = Get-String -Key 'EditClient_Save'
    $btnSave.Location = [System.Drawing.Point]::new(185, 425)
    $btnSave.Size = [System.Drawing.Size]::new(160, 32)
    $btnSave.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $dialog.Controls.Add($btnSave)

    $btnCancel = [System.Windows.Forms.Button]::new()
    $btnCancel.Text = Get-String -Key 'EditClient_Cancel'
    $btnCancel.Location = [System.Drawing.Point]::new(355, 425)
    $btnCancel.Size = [System.Drawing.Size]::new(85, 32)
    $btnCancel.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnCancel.Add_Click({ $dialog.Close() })
    $dialog.Controls.Add($btnCancel)

    # === Save handler ===
    $btnSave.Add_Click({
            if (-not $configLoaded) {
                [System.Windows.Forms.MessageBox]::Show(
                    (Get-String -Key 'EditClient_LoadFailedGuard'),
                    (Get-String -Key 'Msg_Warning'), 'OK',
                    [System.Windows.Forms.MessageBoxIcon]::Warning)
                return
            }
            $btnSave.Enabled = $false
            $btnSave.Text = Get-String -Key 'EditClient_Saving'
            [System.Windows.Forms.Application]::DoEvents()

            try {
                $cm = $script:App.ClientManager
                $cName = $clientName
                $oldDNS = $currentDNS; $newDNS = $txtDNS.Text.Trim()
                $oldEP = $currentEndpoint; $newEP = $txtEndpoint.Text.Trim()
                $oldIPs = $currentAllowedIPs; $newIPs = $txtAllowedIPs.Text.Trim()
                $oldKA = $currentKeepalive; $newKA = ([int]$numKeepalive.Value).ToString()

                $pending = [System.Collections.Generic.List[hashtable]]::new()
                if ($newDNS -ne $oldDNS) { $pending.Add(@{ Param = 'DNS'; Old = $oldDNS; New = $newDNS }) }
                if ($newEP -ne $oldEP) { $pending.Add(@{ Param = 'Endpoint'; Old = $oldEP; New = $newEP }) }
                if ($newIPs -ne $oldIPs) { $pending.Add(@{ Param = 'AllowedIPs'; Old = $oldIPs; New = $newIPs }) }
                if ($newKA -ne $oldKA) { $pending.Add(@{ Param = 'PersistentKeepalive'; Old = $oldKA; New = $newKA }) }

                $items = [System.Collections.Generic.List[hashtable]]::new()
                foreach ($ch in $pending) {
                    try {
                        $r = $cm.ModifyClient($cName, $ch.Param, $ch.New)
                        $okProp = $r.PSObject.Properties['ok']
                        if ($okProp -and $okProp.Value) {
                            $items.Add(@{ Param = $ch.Param; Old = $ch.Old; New = $ch.New; Ok = $true; Error = $null })
                        } else {
                            $eProp = $r.PSObject.Properties['error']
                            $items.Add(@{ Param = $ch.Param; Old = $ch.Old; New = $ch.New; Ok = $false;
                                    Error = $(if ($eProp) { $eProp.Value } else { Get-String -Key 'Error_ServerUnknown' })
                                })
                        }
                    } catch {
                        $items.Add(@{ Param = $ch.Param; Old = $ch.Old; New = $ch.New; Ok = $false; Error = $_.Exception.Message })
                    }
                }
                $outcome = $items

                $changes = @(); $errors = @()
                foreach ($it in @($outcome)) {
                    if ($it.Ok) { $changes += "$($it.Param): '$($it.Old)' → '$($it.New)'" }
                    else { $errors += "$($it.Param): $($it.Error)" }
                }

                $report = ''
                if ($changes.Count -gt 0) {
                    $report += (Get-String -Key 'EditClient_Saved') + "`n"
                    foreach ($c in $changes) { $report += "  ✓ $c`n" }
                }
                if ($errors.Count -gt 0) {
                    $report += "`n" + (Get-String -Key 'EditClient_Errors') + "`n"
                    foreach ($e in $errors) { $report += "  ✗ $e`n" }
                }
                if ($changes.Count -eq 0 -and $errors.Count -eq 0) {
                    $report = Get-String -Key 'EditClient_NoChanges'
                }
                $report += "`n" + (Get-String -Key 'EditClient_RegenHint')

                $icon = if ($errors.Count -gt 0) { [System.Windows.Forms.MessageBoxIcon]::Warning }
                else { [System.Windows.Forms.MessageBoxIcon]::Information }
                [System.Windows.Forms.MessageBox]::Show(
                    $report,
                    (Get-String -Key 'EditClient_Result'),
                    'OK',
                    $icon)

                if ($changes.Count -gt 0) {
                    $dialog.Close()
                    Refresh-ClientsList
                }
            } catch {
                [System.Windows.Forms.MessageBox]::Show(
                    (Get-String -Key 'EditClient_ErrorSaving') + "`n$($_.Exception.Message)",
                    (Get-String -Key 'Msg_Error'),
                    'OK',
                    [System.Windows.Forms.MessageBoxIcon]::Error)
            } finally {
                $btnSave.Enabled = $true
                $btnSave.Text = Get-String -Key 'EditClient_Save'
            }
        })

    $dialog.ShowDialog($script:MainForm) | Out-Null
    $dialog.Dispose()
}

# =============================================================================
#  ExpiryForm.ps1 - Dialog for managing client expiry (server scripts 6.4.0+)
#  Description: Shows the current expiry and manages it via the 'expiry'
#               command: set (recount from now), extend (add to current),
#               clear (make permanent). Keys, peer and the client .conf are
#               not touched - no reimport or config re-apply is needed.
# =============================================================================
function Show-ExpiryForm {
    param([System.Windows.Forms.Form]$ParentForm)

    # Caller may omit -ParentForm; null owner breaks ShowDialog overload binding
    if (-not $ParentForm) { $ParentForm = $script:MainForm }

    if ($script:dgvClients.SelectedRows.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show(
            (Get-String -Key 'Msg_SelectClient'),
            (Get-String -Key 'Msg_Warning'),
            'OK',
            [System.Windows.Forms.MessageBoxIcon]::Warning)
        return
    }

    if (-not $script:App.ClientManager) {
        [System.Windows.Forms.MessageBox]::Show(
            (Get-String -Key 'Msg_ConnectFirst'),
            (Get-String -Key 'Msg_Warning'),
            'OK',
            [System.Windows.Forms.MessageBoxIcon]::Warning)
        return
    }

    $clientName = [string]$script:dgvClients.SelectedRows[0].Cells['Name'].Value

    # === Load the current expiry ('expiry <name>' without an action shows it) ===
    $currentExpiresAt = $null
    $currentExpiryError = $false
    try {
        $cm = $script:App.ClientManager
        $current = $cm.ExpiryShow($clientName)

        $okProp = $current.PSObject.Properties['ok']
        if (-not ($okProp -and $okProp.Value)) {
            $errText = Get-AWGConfigProperty -Object $current -Name 'error'
            throw (Get-String -Key 'Error_ServerReturned' -Params $errText)
        }

        $currentExpiresAt = Get-AWGConfigProperty -Object $current -Name 'expires_at'
        # Non-null expires_at_error: the marker exists but the server cannot
        # parse it - extend refuses, set and clear keep working
        $errMarkerProp = $current.PSObject.Properties['expires_at_error']
        if ($errMarkerProp -and $errMarkerProp.Value) { $currentExpiryError = $true }
    } catch {
        [System.Windows.Forms.MessageBox]::Show(
            (Get-String -Key 'Expiry_LoadError' -Params $_.Exception.Message),
            (Get-String -Key 'Msg_Error'),
            'OK',
            [System.Windows.Forms.MessageBoxIcon]::Error)
        return
    }

    # Current state line: date + remaining, unreadable marker, or permanent
    $currentText = ''
    if ($currentExpiryError) {
        $currentText = Get-String -Key 'Expiry_Unreadable'
    } elseif ($null -ne $currentExpiresAt) {
        $expiry = Get-AWGExpiryStatus -ExpiresAt $currentExpiresAt
        if ($expiry['ExpiryDate']) {
            $currentText = '{0}  ({1})' -f $expiry['ExpiryDate'].ToString('dd.MM.yyyy HH:mm'), $expiry['Text']
        } else {
            $currentText = [string]$expiry['Text']
        }
    } else {
        $currentText = Get-String -Key 'Status_Permanent'
    }

    # extend needs an existing readable term: the server refuses it on
    # permanent clients and unreadable markers ("client has no expiry, use set")
    $extendable = ((-not $currentExpiryError) -and ($null -ne $currentExpiresAt))

    $dialog = [System.Windows.Forms.Form]::new()
    $dialog.Text = Get-String -Key 'Expiry_Title' -Params $clientName
    $dialog.Size = [System.Drawing.Size]::new(480, 445)
    $dialog.StartPosition = 'CenterParent'
    $dialog.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $dialog.MaximizeBox = $false
    $dialog.MinimizeBox = $false
    $dialog.Font = [System.Drawing.Font]::new('Segoe UI', 9)

    # === Current expiry group ===
    $grpCurrent = [System.Windows.Forms.GroupBox]::new()
    $grpCurrent.Text = Get-String -Key 'Expiry_Current'
    $grpCurrent.Location = [System.Drawing.Point]::new(15, 15)
    $grpCurrent.Size = [System.Drawing.Size]::new(435, 62)
    $dialog.Controls.Add($grpCurrent)

    $lblCurrent = [System.Windows.Forms.Label]::new()
    $lblCurrent.Text = $currentText
    $lblCurrent.Location = [System.Drawing.Point]::new(15, 27)
    $lblCurrent.AutoSize = $true
    $lblCurrent.Font = [System.Drawing.Font]::new('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
    $grpCurrent.Controls.Add($lblCurrent)

    # === Action group ===
    $grpAction = [System.Windows.Forms.GroupBox]::new()
    $grpAction.Text = Get-String -Key 'Expiry_Action'
    $grpAction.Location = [System.Drawing.Point]::new(15, 92)
    $grpAction.Size = [System.Drawing.Size]::new(435, 205)
    $dialog.Controls.Add($grpAction)

    $rbSet = [System.Windows.Forms.RadioButton]::new()
    $rbSet.Text = Get-String -Key 'Expiry_Set'
    $rbSet.Location = [System.Drawing.Point]::new(15, 22)
    $rbSet.AutoSize = $true
    # Default to set: a repeated request just recounts the term from the
    # retry moment, while a repeated extend adds the term twice
    $rbSet.Checked = $true
    $grpAction.Controls.Add($rbSet)

    $rbExtend = [System.Windows.Forms.RadioButton]::new()
    $rbExtend.Text = Get-String -Key 'Expiry_Extend'
    $rbExtend.Location = [System.Drawing.Point]::new(15, 47)
    $rbExtend.AutoSize = $true
    $rbExtend.Enabled = $extendable
    $grpAction.Controls.Add($rbExtend)

    $lblExtendNote = [System.Windows.Forms.Label]::new()
    $lblExtendNote.Text = Get-String -Key 'Expiry_ExtendUnavailable'
    $lblExtendNote.Location = [System.Drawing.Point]::new(32, 68)
    $lblExtendNote.Size = [System.Drawing.Size]::new(390, 16)
    $lblExtendNote.ForeColor = [System.Drawing.Color]::Gray
    $lblExtendNote.Font = [System.Drawing.Font]::new('Segoe UI', 8)
    $lblExtendNote.Visible = -not $extendable
    $grpAction.Controls.Add($lblExtendNote)

    $rbClear = [System.Windows.Forms.RadioButton]::new()
    $rbClear.Text = Get-String -Key 'Expiry_Clear'
    $rbClear.Location = [System.Drawing.Point]::new(15, 90)
    $rbClear.AutoSize = $true
    $grpAction.Controls.Add($rbClear)

    $lblDuration = [System.Windows.Forms.Label]::new()
    $lblDuration.Text = Get-String -Key 'AddClient_Duration'
    $lblDuration.Location = [System.Drawing.Point]::new(25, 124)
    $lblDuration.AutoSize = $true
    $grpAction.Controls.Add($lblDuration)

    $numDuration = [System.Windows.Forms.NumericUpDown]::new()
    $numDuration.Location = [System.Drawing.Point]::new(90, 121)
    $numDuration.Size = [System.Drawing.Size]::new(70, 23)
    $numDuration.Minimum = 1
    # Server contract for the duration number: 1..999999, no leading zero
    $numDuration.Maximum = 999999
    $numDuration.Value = 30
    $grpAction.Controls.Add($numDuration)

    $cboUnit = [System.Windows.Forms.ComboBox]::new()
    $cboUnit.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $cboUnit.Items.AddRange(@(
            (Get-String -Key 'AddClient_UnitHours'),
            (Get-String -Key 'AddClient_UnitDays'),
            (Get-String -Key 'AddClient_UnitWeeks')
        ))
    $cboUnit.SelectedIndex = 1
    $cboUnit.Location = [System.Drawing.Point]::new(170, 121)
    $cboUnit.Size = [System.Drawing.Size]::new(110, 23)
    $grpAction.Controls.Add($cboUnit)

    $lblActionHint = [System.Windows.Forms.Label]::new()
    $lblActionHint.Location = [System.Drawing.Point]::new(15, 155)
    $lblActionHint.Size = [System.Drawing.Size]::new(405, 40)
    $lblActionHint.ForeColor = [System.Drawing.Color]::Gray
    $lblActionHint.Font = [System.Drawing.Font]::new('Segoe UI', 8)
    $grpAction.Controls.Add($lblActionHint)

    # === Info panel ===
    $lblInfo = [System.Windows.Forms.Label]::new()
    $lblInfo.Text = Get-String -Key 'Expiry_Info'
    $lblInfo.Location = [System.Drawing.Point]::new(15, 305)
    $lblInfo.Size = [System.Drawing.Size]::new(435, 40)
    $lblInfo.ForeColor = [System.Drawing.Color]::Gray
    $lblInfo.Font = [System.Drawing.Font]::new('Segoe UI', 8)
    $dialog.Controls.Add($lblInfo)

    # === Buttons ===
    $btnApply = [System.Windows.Forms.Button]::new()
    $btnApply.Text = Get-String -Key 'Expiry_Apply'
    $btnApply.Location = [System.Drawing.Point]::new(175, 360)
    $btnApply.Size = [System.Drawing.Size]::new(140, 32)
    $btnApply.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $dialog.Controls.Add($btnApply)

    $btnCancel = [System.Windows.Forms.Button]::new()
    $btnCancel.Text = Get-String -Key 'Expiry_Cancel'
    $btnCancel.Location = [System.Drawing.Point]::new(325, 360)
    $btnCancel.Size = [System.Drawing.Size]::new(90, 32)
    $btnCancel.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnCancel.Add_Click({ $dialog.Close() })
    $dialog.Controls.Add($btnCancel)

    # === Per-action UI refresh ===
    function Update-ActionUi {
        $isTermAction = ($rbSet.Checked -or $rbExtend.Checked)
        $numDuration.Enabled = $isTermAction
        $cboUnit.Enabled = $isTermAction
        if ($rbSet.Checked) {
            $lblActionHint.Text = Get-String -Key 'Expiry_SetHint'
        } elseif ($rbExtend.Checked) {
            $lblActionHint.Text = Get-String -Key 'Expiry_ExtendHint'
        } else {
            $lblActionHint.Text = Get-String -Key 'Expiry_ClearHint'
        }
    }

    $rbSet.Add_CheckedChanged({ Update-ActionUi })
    $rbExtend.Add_CheckedChanged({ Update-ActionUi })
    $rbClear.Add_CheckedChanged({ Update-ActionUi })
    Update-ActionUi

    # === Apply handler ===
    $btnApply.Add_Click({
            $btnApply.Enabled = $false
            $btnApply.Text = Get-String -Key 'Expiry_Applying'
            [System.Windows.Forms.Application]::DoEvents()

            try {
                $cm = $script:App.ClientManager

                if ($rbClear.Checked) {
                    $result = $cm.ExpiryClear($clientName)
                } else {
                    # [int] from NumericUpDown: a leading zero can never reach the server
                    $unitLetter = switch ($cboUnit.SelectedIndex) {
                        0 { 'h' }
                        1 { 'd' }
                        2 { 'w' }
                    }
                    $duration = "$([int]$numDuration.Value)$unitLetter"
                    # Server contract: 1..999999 without a leading zero
                    if ($duration -notmatch '^[1-9][0-9]{0,5}[hdw]$') {
                        throw (Get-String -Key 'Expiry_InvalidDuration')
                    }

                    if ($rbSet.Checked) {
                        $result = $cm.ExpirySet($clientName, $duration)
                    } else {
                        $result = $cm.ExpiryExtend($clientName, $duration)
                    }
                }

                $okProp = $result.PSObject.Properties['ok']
                if (-not ($okProp -and $okProp.Value)) {
                    $errText = Get-AWGConfigProperty -Object $result -Name 'error'
                    throw (Get-String -Key 'Error_ServerReturned' -Params $errText)
                }

                # Build the report from the response envelope
                $changed = Get-AWGConfigProperty -Object $result -Name 'changed'
                if ($changed) {
                    $report = (Get-String -Key 'Expiry_Changed' -Params $clientName) + "`n"
                } else {
                    # Success without changes: e.g. a repeated clear
                    $report = (Get-String -Key 'Expiry_NotChanged') + "`n"
                }

                $newExpiresAt = Get-AWGConfigProperty -Object $result -Name 'expires_at'
                if ($newExpiresAt) {
                    $newExpiry = Get-AWGExpiryStatus -ExpiresAt $newExpiresAt
                    if ($newExpiry['ExpiryDate']) {
                        $newText = '{0}  ({1})' -f $newExpiry['ExpiryDate'].ToString('dd.MM.yyyy HH:mm'), $newExpiry['Text']
                    } else {
                        $newText = [string]$newExpiry['Text']
                    }
                    $report += (Get-String -Key 'Expiry_NewExpiry' -Params $newText) + "`n"
                } else {
                    $report += (Get-String -Key 'Expiry_NewPermanent') + "`n"
                }

                $previous = Get-AWGConfigProperty -Object $result -Name 'previous'
                if ($previous) {
                    try {
                        $prevDate = [DateTimeOffset]::FromUnixTimeSeconds([long]$previous).LocalDateTime
                        $report += (Get-String -Key 'Expiry_Previous' -Params $prevDate.ToString('dd.MM.yyyy HH:mm'))
                    } catch { }
                }

                [System.Windows.Forms.MessageBox]::Show(
                    $report,
                    (Get-String -Key 'Expiry_ResultTitle'),
                    'OK',
                    [System.Windows.Forms.MessageBoxIcon]::Information)

                $dialog.Close()
                Refresh-ClientsList
            } catch {
                [System.Windows.Forms.MessageBox]::Show(
                    (Get-String -Key 'Expiry_Error' -Params $_.Exception.Message),
                    (Get-String -Key 'Msg_Error'),
                    'OK',
                    [System.Windows.Forms.MessageBoxIcon]::Error)
            } finally {
                $btnApply.Enabled = $true
                $btnApply.Text = Get-String -Key 'Expiry_Apply'
            }
        })

    $dialog.AcceptButton = $btnApply
    $dialog.CancelButton = $btnCancel

    $dialog.ShowDialog($ParentForm) | Out-Null
    $dialog.Dispose()
}

#requires -Version 7.5
# =============================================================================
#  ViewConfigForm.ps1 - View client .conf and QR code
#  Description: Displays client configuration text and QR codes.
#               Supports both WireGuard-compatible and Amnezia VPN QR types.
# =============================================================================
function Show-ViewConfigForm {
    if ($script:dgvClients.SelectedRows.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show(
            (Get-String -Key 'Msg_SelectClient'),
            (Get-String -Key 'Msg_Warning'),
            'OK',
            [System.Windows.Forms.MessageBoxIcon]::Warning)
        return
    }
    if ($null -eq $script:App.ClientManager) {
        [System.Windows.Forms.MessageBox]::Show(
            (Get-String -Key 'Msg_ConnectFirst'),
            (Get-String -Key 'Msg_Warning'),
            'OK',
            [System.Windows.Forms.MessageBoxIcon]::Warning)
        return
    }

    $clientName = [string]$script:dgvClients.SelectedRows[0].Cells['Name'].Value

    # Temp directory for QR PNG files
    $tempDir = Join-Path $env:TEMP 'AWGAdmin'
    if (-not (Test-Path $tempDir)) { New-Item -ItemType Directory -Path $tempDir | Out-Null }
    $tempQr = Join-Path $tempDir ('qr_{0}_{1}.png' -f $clientName, ([guid]::NewGuid().ToString('N').Substring(0, 8)))

    $dialog = [System.Windows.Forms.Form]::new()
    $dialog.Text = Get-String -Key 'ViewConfig_Title' -Params $clientName
    $dialog.Size = [System.Drawing.Size]::new(860, 600)
    $dialog.StartPosition = 'CenterParent'
    $dialog.Font = [System.Drawing.Font]::new('Segoe UI', 9)

    # === Header ===
    $lblHeader = [System.Windows.Forms.Label]::new()
    $lblHeader.Text = Get-String -Key 'ViewConfig_Client' -Params $clientName
    $lblHeader.Font = [System.Drawing.Font]::new('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
    $lblHeader.Location = [System.Drawing.Point]::new(12, 12)
    $lblHeader.AutoSize = $true
    [void]$dialog.Controls.Add($lblHeader)

    # === Split container ===
    $split = [System.Windows.Forms.SplitContainer]::new()
    $split.Location = [System.Drawing.Point]::new(12, 40)
    $split.Size = [System.Drawing.Size]::new(820, 440)
    $split.SplitterDistance = 500
    $split.FixedPanel = [System.Windows.Forms.FixedPanel]::Panel2
    [void]$dialog.Controls.Add($split)

    # --- Left: .conf ---
    $txtConfig = [System.Windows.Forms.TextBox]::new()
    $txtConfig.Multiline = $true
    $txtConfig.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical
    $txtConfig.ReadOnly = $true
    $txtConfig.Font = [System.Drawing.Font]::new('Consolas', 10)
    $txtConfig.Dock = [System.Windows.Forms.DockStyle]::Fill
    $txtConfig.BackColor = [System.Drawing.Color]::FromArgb(250, 250, 250)
    $txtConfig.WordWrap = $false
    $txtConfig.Text = Get-String -Key 'ViewConfig_Loading'
    [void]$split.Panel1.Controls.Add($txtConfig)

    # --- Right: QR ---
    $qrPanel = [System.Windows.Forms.Panel]::new()
    $qrPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
    $qrPanel.Padding = [System.Windows.Forms.Padding]::new(8)
    [void]$split.Panel2.Controls.Add($qrPanel)

    $lblQrKind = [System.Windows.Forms.Label]::new()
    $lblQrKind.Text = Get-String -Key 'ViewConfig_QrKind'
    $lblQrKind.Location = [System.Drawing.Point]::new(8, 0)
    $lblQrKind.AutoSize = $true
    [void]$qrPanel.Controls.Add($lblQrKind)

    $cboQrKind = [System.Windows.Forms.ComboBox]::new()
    $cboQrKind.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    [void]$cboQrKind.Items.Add((Get-String -Key 'ViewConfig_QrWireGuard'))
    [void]$cboQrKind.Items.Add((Get-String -Key 'ViewConfig_QrAmnezia'))
    $cboQrKind.SelectedIndex = 0
    $cboQrKind.Location = [System.Drawing.Point]::new(8, 28)
    $cboQrKind.Size = [System.Drawing.Size]::new(290, 23)
    [void]$qrPanel.Controls.Add($cboQrKind)

    $pnlPicture = [System.Windows.Forms.Panel]::new()
    $pnlPicture.Location = [System.Drawing.Point]::new(8, 58)
    $pnlPicture.Size = [System.Drawing.Size]::new(290, 300)
    $pnlPicture.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $pnlPicture.BackColor = [System.Drawing.Color]::White
    [void]$qrPanel.Controls.Add($pnlPicture)

    $picQr = [System.Windows.Forms.PictureBox]::new()
    $picQr.Dock = [System.Windows.Forms.DockStyle]::Fill
    $picQr.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::Zoom
    [void]$pnlPicture.Controls.Add($picQr)

    $lblQrHint = [System.Windows.Forms.Label]::new()
    $lblQrHint.Text = Get-String -Key 'ViewConfig_QrHint'
    $lblQrHint.Location = [System.Drawing.Point]::new(8, 364)
    $lblQrHint.Size = [System.Drawing.Size]::new(292, 50)
    $lblQrHint.ForeColor = [System.Drawing.Color]::Gray
    $lblQrHint.Font = [System.Drawing.Font]::new('Segoe UI', 8)
    [void]$qrPanel.Controls.Add($lblQrHint)

    # === Buttons ===
    $btnCopy = [System.Windows.Forms.Button]::new()
    $btnCopy.Text = Get-String -Key 'ViewConfig_Copy'
    $btnCopy.Location = [System.Drawing.Point]::new(12, 495)
    $btnCopy.Size = [System.Drawing.Size]::new(160, 32)
    [void]$dialog.Controls.Add($btnCopy)

    $btnSaveConf = [System.Windows.Forms.Button]::new()
    $btnSaveConf.Text = Get-String -Key 'ViewConfig_SaveConf'
    $btnSaveConf.Location = [System.Drawing.Point]::new(180, 495)
    $btnSaveConf.Size = [System.Drawing.Size]::new(150, 32)
    [void]$dialog.Controls.Add($btnSaveConf)

    $btnSaveQr = [System.Windows.Forms.Button]::new()
    $btnSaveQr.Text = Get-String -Key 'ViewConfig_SaveQr'
    $btnSaveQr.Location = [System.Drawing.Point]::new(338, 495)
    $btnSaveQr.Size = [System.Drawing.Size]::new(140, 32)
    [void]$dialog.Controls.Add($btnSaveQr)

    $btnClose = [System.Windows.Forms.Button]::new()
    $btnClose.Text = Get-String -Key 'ViewConfig_Close'
    $btnClose.Location = [System.Drawing.Point]::new(745, 495)
    $btnClose.Size = [System.Drawing.Size]::new(90, 32)
    $btnClose.Add_Click({ $dialog.Close() })
    [void]$dialog.Controls.Add($btnClose)

    # === QR loading ===
    function Load-Qr {
        $kind = if ($cboQrKind.SelectedIndex -eq 1) { 'vpnuri' } else { 'png' }

        if ($picQr.Image) { $picQr.Image.Dispose(); $picQr.Image = $null }
        if ($picQr.Tag) { $picQr.Tag.Dispose(); $picQr.Tag = $null }

        # Draw "Loading..." text while waiting for download
        $picQr.BackColor = [System.Drawing.Color]::White
        $loadingBmp = [System.Drawing.Bitmap]::new($pnlPicture.Width, $pnlPicture.Height)
        $g = [System.Drawing.Graphics]::FromImage($loadingBmp)
        $g.Clear([System.Drawing.Color]::White)
        $font = [System.Drawing.Font]::new('Segoe UI', 14)
        $sf = [System.Drawing.StringFormat]::new()
        $sf.Alignment = [System.Drawing.StringAlignment]::Center
        $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
        $g.DrawString((Get-String -Key 'ViewConfig_Loading'), $font, [System.Drawing.Brushes]::Gray, [System.Drawing.RectangleF]::new(0, 0, $loadingBmp.Width, $loadingBmp.Height), $sf)
        $picQr.Image = $loadingBmp
        $g.Dispose()
        $font.Dispose()
        $sf.Dispose()

        [void][System.Windows.Forms.Application]::DoEvents()

        $sshMgr = $script:App.SSHManager
        $cName = $clientName
        $dst = $tempQr

        # Remove stale temp file so a failed download can't leave a QR of another kind
        Remove-Item -LiteralPath $dst -Force -ErrorAction SilentlyContinue

        $ok = $sshMgr.DownloadQR($cName, $dst, $kind)

        if ($ok -and (Test-Path -LiteralPath $tempQr)) {
            # Release the placeholder bitmap before assigning the real image
            if ($picQr.Image) { $picQr.Image.Dispose() }
            $ms = [System.IO.MemoryStream]::new([System.IO.File]::ReadAllBytes($tempQr))
            $picQr.Image = [System.Drawing.Image]::FromStream($ms)
            $picQr.Tag = $ms
            $picQr.BackColor = [System.Drawing.Color]::White
        } else {
            $picQr.BackColor = [System.Drawing.Color]::White
            [System.Windows.Forms.MessageBox]::Show(
                (Get-String -Key 'ViewConfig_QRNotFound') + "`n`n" + (Get-String -Key 'ViewConfig_QRNotFoundDetail'),
                (Get-String -Key 'Msg_Warning'),
                'OK',
                [System.Windows.Forms.MessageBoxIcon]::Warning)
        }
    }

    $cboQrKind.Add_SelectedIndexChanged({ Load-Qr })

    # === Load config and QR ===
    $dialog.Add_Shown({
            $cm = $script:App.ClientManager
            try {
                $txtConfig.Text = $cm.GetClientConfig($clientName)
            } catch {
                $txtConfig.Text = Get-String -Key 'ViewConfig_LoadError'
                [System.Windows.Forms.MessageBox]::Show(
                    (Get-String -Key 'Error_ConfigLoad' -Params $_.Exception.Message),
                    (Get-String -Key 'Msg_Error'),
                    'OK',
                    [System.Windows.Forms.MessageBoxIcon]::Error)
            }
            Load-Qr
        })

    # === Copy .conf ===
    $btnCopy.Add_Click({
            if ($txtConfig.Text -and $txtConfig.Text -ne (Get-String -Key 'ViewConfig_Loading') -and
                $txtConfig.Text -ne (Get-String -Key 'ViewConfig_LoadError')) {
                [System.Windows.Forms.Clipboard]::SetText($txtConfig.Text)
                $btnCopy.Text = Get-String -Key 'ViewConfig_CopyDone'
                $timer = [System.Windows.Forms.Timer]::new()
                $timer.Interval = 1500
                $timer.Add_Tick({
                        $btnCopy.Text = Get-String -Key 'ViewConfig_Copy'
                        $this.Stop()
                        $this.Dispose()
                    })
                $timer.Start()
            }
        })

    # === Save .conf ===
    $btnSaveConf.Add_Click({
            if ($txtConfig.Text -and $txtConfig.Text -notin @((Get-String -Key 'ViewConfig_Loading'), (Get-String -Key 'ViewConfig_LoadError'))) {
                $sd = [System.Windows.Forms.SaveFileDialog]::new()
                $sd.Filter = 'AmneziaWG Configuration (*.conf)|*.conf|All files (*.*)|*.*'
                $sd.FileName = "$clientName.conf"
                if ($sd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
                    try {
                        $txtConfig.Text | Set-Content -LiteralPath $sd.FileName -Encoding UTF8 -NoNewline
                        [System.Windows.Forms.MessageBox]::Show(
                            (Get-String -Key 'ViewConfig_FileSaved') + " $($sd.FileName)",
                            (Get-String -Key 'Msg_Info'),
                            'OK',
                            [System.Windows.Forms.MessageBoxIcon]::Information)
                    } catch {
                        [System.Windows.Forms.MessageBox]::Show(
                            (Get-String -Key 'Error_ConfigSave' -Params $_.Exception.Message),
                            (Get-String -Key 'Msg_Error'),
                            'OK',
                            [System.Windows.Forms.MessageBoxIcon]::Error)
                    }
                }
            }
        })

    # === Save QR ===
    $btnSaveQr.Add_Click({
            if ($picQr.Image -and (Test-Path -LiteralPath $tempQr)) {
                $sd = [System.Windows.Forms.SaveFileDialog]::new()
                $sd.Filter = 'PNG Image (*.png)|*.png'
                $sd.FileName = "$clientName" + $(if ($cboQrKind.SelectedIndex -eq 1) { '.vpnuri.png' } else { '.png' })
                if ($sd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
                    try {
                        Copy-Item -LiteralPath $tempQr -Destination $sd.FileName -Force
                        [System.Windows.Forms.MessageBox]::Show(
                            (Get-String -Key 'ViewConfig_FileSaved') + " $($sd.FileName)",
                            (Get-String -Key 'Msg_Info'),
                            'OK',
                            [System.Windows.Forms.MessageBoxIcon]::Information)
                    } catch {
                        [System.Windows.Forms.MessageBox]::Show(
                            (Get-String -Key 'Error_ConfigSave' -Params $_.Exception.Message),
                            (Get-String -Key 'Msg_Error'),
                            'OK',
                            [System.Windows.Forms.MessageBoxIcon]::Error)
                    }
                }
            } else {
                [System.Windows.Forms.MessageBox]::Show(
                    (Get-String -Key 'Error_QRNotLoaded'),
                    (Get-String -Key 'Msg_Warning'),
                    'OK',
                    [System.Windows.Forms.MessageBoxIcon]::Warning)
            }
        })

    # === Cleanup temp files ===
    $dialog.Add_FormClosed({
            if ($picQr.Image) { $picQr.Image.Dispose() }
            if ($picQr.Tag) { $picQr.Tag.Dispose() }
            Remove-Item -LiteralPath $tempQr -Force -ErrorAction SilentlyContinue
        })

    $dialog.ShowDialog($script:MainForm) | Out-Null
    $dialog.Dispose()
}

#requires -Version 7.5
# =============================================================================
#  ProfileForm.ps1 - Dialog for creating/editing server profile
#  Description: Dialog for creating and editing SSH server profiles.
#               Supports key-based and password authentication.
#               Passwords are stored encrypted using DPAPI.
# =============================================================================
function Show-ProfileForm {
    param(
        [System.Windows.Forms.Form]$ParentForm,
        $ProfileManager,
        [string]$Mode = 'Add',
        $ExistingProfile = $null
    )

    $dialog = [System.Windows.Forms.Form]::new()
    $dialog.Text = if ($Mode -eq 'Add') { Get-String -Key 'Profile_Title_Add' } else { Get-String -Key 'Profile_Title_Edit' }
    $dialog.Size = [System.Drawing.Size]::new(480, 520)
    $dialog.StartPosition = 'CenterParent'
    $dialog.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $dialog.MaximizeBox = $false
    $dialog.Font = [System.Drawing.Font]::new('Segoe UI', 9)

    # === Connection parameters group ===
    $grpConnection = [System.Windows.Forms.GroupBox]::new()
    $grpConnection.Text = Get-String -Key 'Profile_Connection'
    $grpConnection.Location = [System.Drawing.Point]::new(15, 15)
    $grpConnection.Size = [System.Drawing.Size]::new(440, 160)
    $dialog.Controls.Add($grpConnection)

    $lblProfileName = [System.Windows.Forms.Label]::new()
    $lblProfileName.Text = Get-String -Key 'Profile_Name'
    $lblProfileName.Location = [System.Drawing.Point]::new(15, 30)
    $lblProfileName.AutoSize = $true
    $grpConnection.Controls.Add($lblProfileName)

    $txtProfileName = [System.Windows.Forms.TextBox]::new()
    $txtProfileName.Location = [System.Drawing.Point]::new(150, 27)
    $txtProfileName.Size = [System.Drawing.Size]::new(270, 23)
    if ($ExistingProfile) { $txtProfileName.Text = $ExistingProfile.Name }
    $grpConnection.Controls.Add($txtProfileName)

    $lblHost = [System.Windows.Forms.Label]::new()
    $lblHost.Text = Get-String -Key 'Profile_Host'
    $lblHost.Location = [System.Drawing.Point]::new(15, 60)
    $lblHost.AutoSize = $true
    $grpConnection.Controls.Add($lblHost)

    $txtHost = [System.Windows.Forms.TextBox]::new()
    $txtHost.Location = [System.Drawing.Point]::new(150, 57)
    $txtHost.Size = [System.Drawing.Size]::new(270, 23)
    if ($ExistingProfile) { $txtHost.Text = $ExistingProfile.Host }
    $grpConnection.Controls.Add($txtHost)

    $lblPort = [System.Windows.Forms.Label]::new()
    $lblPort.Text = Get-String -Key 'Profile_Port'
    $lblPort.Location = [System.Drawing.Point]::new(15, 90)
    $lblPort.AutoSize = $true
    $grpConnection.Controls.Add($lblPort)

    $numPort = [System.Windows.Forms.NumericUpDown]::new()
    $numPort.Location = [System.Drawing.Point]::new(150, 87)
    $numPort.Size = [System.Drawing.Size]::new(80, 23)
    $numPort.Minimum = 1
    $numPort.Maximum = 65535
    $numPort.Value = if ($ExistingProfile -and $ExistingProfile.Port) { $ExistingProfile.Port } else { 22 }
    $grpConnection.Controls.Add($numPort)

    $lblUser = [System.Windows.Forms.Label]::new()
    $lblUser.Text = Get-String -Key 'Profile_User'
    $lblUser.Location = [System.Drawing.Point]::new(15, 120)
    $lblUser.AutoSize = $true
    $grpConnection.Controls.Add($lblUser)

    $txtUser = [System.Windows.Forms.TextBox]::new()
    $txtUser.Location = [System.Drawing.Point]::new(150, 117)
    $txtUser.Size = [System.Drawing.Size]::new(270, 23)
    $txtUser.Text = if ($ExistingProfile -and $ExistingProfile.User) { $ExistingProfile.User } else { 'root' }
    $grpConnection.Controls.Add($txtUser)

    # === Authentication group ===
    $grpAuth = [System.Windows.Forms.GroupBox]::new()
    $grpAuth.Text = Get-String -Key 'Profile_Auth'
    $grpAuth.Location = [System.Drawing.Point]::new(15, 185)
    $grpAuth.Size = [System.Drawing.Size]::new(440, 200)
    $dialog.Controls.Add($grpAuth)

    $rbKey = [System.Windows.Forms.RadioButton]::new()
    $rbKey.Text = Get-String -Key 'Profile_Key'
    $rbKey.Location = [System.Drawing.Point]::new(15, 25)
    $rbKey.AutoSize = $true
    $rbKey.Checked = $true
    $grpAuth.Controls.Add($rbKey)

    $lblKeyPath = [System.Windows.Forms.Label]::new()
    $lblKeyPath.Text = Get-String -Key 'Profile_KeyPath'
    $lblKeyPath.Location = [System.Drawing.Point]::new(35, 55)
    $lblKeyPath.AutoSize = $true
    $grpAuth.Controls.Add($lblKeyPath)

    $txtKeyPath = [System.Windows.Forms.TextBox]::new()
    $txtKeyPath.Location = [System.Drawing.Point]::new(35, 80)
    $txtKeyPath.Size = [System.Drawing.Size]::new(300, 23)
    if ($ExistingProfile -and $ExistingProfile.PrivateKeyPath) {
        $txtKeyPath.Text = $ExistingProfile.PrivateKeyPath
        $rbKey.Checked = $true
    }
    $grpAuth.Controls.Add($txtKeyPath)

    $btnBrowseKey = [System.Windows.Forms.Button]::new()
    $btnBrowseKey.Text = '...'
    $btnBrowseKey.Location = [System.Drawing.Point]::new(345, 78)
    $btnBrowseKey.Size = [System.Drawing.Size]::new(30, 26)
    $btnBrowseKey.Add_Click({
            $openDialog = [System.Windows.Forms.OpenFileDialog]::new()
            $openDialog.Filter = 'Private keys|*|All files (*.*)|*.*'
            $openDialog.Title = Get-String -Key 'Profile_SelectKeyTitle'
            $openDialog.InitialDirectory = "$env:USERPROFILE\.ssh"

            if ($openDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
                $txtKeyPath.Text = $openDialog.FileName
            }
        })
    $grpAuth.Controls.Add($btnBrowseKey)

    $rbPassword = [System.Windows.Forms.RadioButton]::new()
    $rbPassword.Text = Get-String -Key 'Profile_Password'
    $rbPassword.Location = [System.Drawing.Point]::new(15, 115)
    $rbPassword.AutoSize = $true
    $grpAuth.Controls.Add($rbPassword)

    $txtPassword = [System.Windows.Forms.TextBox]::new()
    $txtPassword.UseSystemPasswordChar = $true
    $txtPassword.Location = [System.Drawing.Point]::new(35, 158)
    $txtPassword.Size = [System.Drawing.Size]::new(340, 23)
    if ($ExistingProfile -and $ExistingProfile.PasswordEncrypted) {
        $txtPassword.Text = $ExistingProfile.PasswordEncrypted
        $rbPassword.Checked = $true
        $rbKey.Checked = $false
    }
    $grpAuth.Controls.Add($txtPassword)

    $lblWarning = [System.Windows.Forms.Label]::new()
    $lblWarning.Text = Get-String -Key 'Profile_PasswordWarning'
    $lblWarning.Location = [System.Drawing.Point]::new(35, 135)
    $lblWarning.AutoSize = $true
    $lblWarning.ForeColor = [System.Drawing.Color]::Orange
    $lblWarning.Font = [System.Drawing.Font]::new('Segoe UI', 8)
    $grpAuth.Controls.Add($lblWarning)

    $rbKey.Add_CheckedChanged({
            $txtKeyPath.Enabled = $rbKey.Checked
            $btnBrowseKey.Enabled = $rbKey.Checked
            $txtPassword.Enabled = -not $rbKey.Checked
        })

    $rbPassword.Add_CheckedChanged({
            $txtKeyPath.Enabled = -not $rbPassword.Checked
            $btnBrowseKey.Enabled = -not $rbPassword.Checked
            $txtPassword.Enabled = $rbPassword.Checked
        })

    $txtPassword.Enabled = $false

    # === Buttons ===
    $btnSave = [System.Windows.Forms.Button]::new()
    $btnSave.Text = if ($Mode -eq 'Add') { Get-String -Key 'Profile_Create' } else { Get-String -Key 'Profile_Save' }
    $btnSave.Location = [System.Drawing.Point]::new(195, 420)
    $btnSave.Size = [System.Drawing.Size]::new(120, 32)
    $btnSave.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $dialog.Controls.Add($btnSave)

    $btnCancel = [System.Windows.Forms.Button]::new()
    $btnCancel.Text = Get-String -Key 'Profile_Cancel'
    $btnCancel.Location = [System.Drawing.Point]::new(325, 420)
    $btnCancel.Size = [System.Drawing.Size]::new(90, 32)
    $btnCancel.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnCancel.Add_Click({ $dialog.Close() })
    $dialog.Controls.Add($btnCancel)

    # === Validation and save ===
    $btnSave.Add_Click({
            $errors = @()

            if ([string]::IsNullOrWhiteSpace($txtProfileName.Text)) {
                $errors += Get-String -Key 'Profile_Validate_Name'
            }

            if ([string]::IsNullOrWhiteSpace($txtHost.Text)) {
                $errors += Get-String -Key 'Profile_Validate_Host'
            }

            if ($rbKey.Checked -and [string]::IsNullOrWhiteSpace($txtKeyPath.Text)) {
                $errors += Get-String -Key 'Profile_Validate_KeyPath'
            }

            if ($rbKey.Checked -and -not (Test-Path -LiteralPath $txtKeyPath.Text -ErrorAction SilentlyContinue)) {
                $errors += (Get-String -Key 'Profile_Validate_KeyNotFound' -Params $txtKeyPath.Text)
            }

            if ($rbPassword.Checked -and [string]::IsNullOrWhiteSpace($txtPassword.Text)) {
                $errors += Get-String -Key 'Profile_Validate_Password'
            }

            if ($errors.Count -gt 0) {
                [System.Windows.Forms.MessageBox]::Show(
                    (Get-String -Key 'Profile_Validate_Errors') + "`n`n" + ($errors -join "`n"),
                    (Get-String -Key 'Msg_Error'),
                    'OK',
                    [System.Windows.Forms.MessageBoxIcon]::Error)
                return
            }

            $originalName = if ($ExistingProfile) { [string]$ExistingProfile.Name } else { $null }
            $profile = if ($ExistingProfile) { $ExistingProfile } else { [SSHProfile]::new() }

            $profile.Name = $txtProfileName.Text.Trim()
            $profile.Host = $txtHost.Text.Trim()
            $profile.Port = [int]$numPort.Value
            $profile.User = $txtUser.Text.Trim()

            if ($rbKey.Checked) {
                $profile.PrivateKeyPath = $txtKeyPath.Text
                $profile.PasswordEncrypted = $null
            } else {
                $profile.PrivateKeyPath = $null
                $profile.PasswordEncrypted = $txtPassword.Text
            }

            $testConnection = [System.Windows.Forms.MessageBox]::Show(
                (Get-String -Key 'Profile_Test'),
                (Get-String -Key 'Profile_Test'),
                [System.Windows.Forms.MessageBoxButtons]::YesNo,
                [System.Windows.Forms.MessageBoxIcon]::Question)

            if ($testConnection -eq [System.Windows.Forms.DialogResult]::Yes) {
                $btnSave.Enabled = $false
                $btnSave.Text = Get-String -Key 'Profile_Testing'
                [System.Windows.Forms.Application]::DoEvents()

                $sshManager = $null
                try {
                    $sshManager = [SSHManager]::new($profile)
                    $result = $sshManager.InvokeCommand('list --json')

                    if ($result.Success) {
                        [System.Windows.Forms.MessageBox]::Show(
                            (Get-String -Key 'Profile_Test_Success'),
                            (Get-String -Key 'Msg_Info'),
                            'OK',
                            [System.Windows.Forms.MessageBoxIcon]::Information)
                    } else {
                        $continueAnyway = [System.Windows.Forms.MessageBox]::Show(
                            (Get-String -Key 'Profile_Test_Failed' -Params $result.Error),
                            (Get-String -Key 'Msg_Warning'),
                            [System.Windows.Forms.MessageBoxButtons]::YesNo,
                            [System.Windows.Forms.MessageBoxIcon]::Warning)

                        if ($continueAnyway -ne [System.Windows.Forms.DialogResult]::Yes) {
                            return
                        }
                    }
                } catch {
                    $continueAnyway = [System.Windows.Forms.MessageBox]::Show(
                        (Get-String -Key 'Profile_Test_Error' -Params $_.Exception.Message),
                        (Get-String -Key 'Msg_Error'),
                        [System.Windows.Forms.MessageBoxButtons]::YesNo,
                        [System.Windows.Forms.MessageBoxIcon]::Warning)

                    if ($continueAnyway -ne [System.Windows.Forms.DialogResult]::Yes) {
                        return
                    }
                } finally {
                    if ($sshManager) { try { $sshManager.Disconnect() } catch { } }
                    $btnSave.Enabled = $true
                    $btnSave.Text = if ($Mode -eq 'Add') { Get-String -Key 'Profile_Create' } else { Get-String -Key 'Profile_Save' }
                }
            }

            try {
                $ProfileManager.SaveProfile($profile, $originalName)

                $script:App.Profiles = $ProfileManager.LoadAllProfiles()

                [System.Windows.Forms.MessageBox]::Show(
                    (Get-String -Key 'Profile_Saved' -Params $profile.Name),
                    (Get-String -Key 'Msg_Info'),
                    'OK',
                    [System.Windows.Forms.MessageBoxIcon]::Information)

                $dialog.Close()
            } catch {
                [System.Windows.Forms.MessageBox]::Show(
                    (Get-String -Key 'Error_ProfileSave' -Params $_.Exception.Message),
                    (Get-String -Key 'Msg_Error'),
                    'OK',
                    [System.Windows.Forms.MessageBoxIcon]::Error)
            }
        })

    $dialog.ShowDialog($ParentForm) | Out-Null
    $dialog.Dispose()
}