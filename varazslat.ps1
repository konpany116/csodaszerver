#rendszergazda keres
    If (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))
    {
        # Relaunch as an elevated process:
        Start-Process powershell.exe "-ExecutionPolicy","bypass","-File",('"{0}"' -f $MyInvocation.MyCommand.Path) -Verb RunAs
        exit
    }


Add-Type -AssemblyName System.Windows.Forms

# setup

$dhcppath = $PSScriptRoot +'\dhcpsrv.exe'
$FormObject = [System.windows.Forms.Form]
$ButtonObject = [System.Windows.Forms.Button]


$Hello = New-Object $FormObject
$Hello.ClientSize='850,67'
$Hello.Text='koppany varazslatos elkepeszto csodalatos elkepeszto bamulatos muveszi mindenhato minecraft osszecsatlakoztato eszkoze'
$Hello.BackColor = '#ffffff'

$dhcpgomb = New-Object $ButtonObject
$dhcpgomb.Text = "kikapcs"
$dhcpgomb.AutoSize = $true
$dhcpgomb.Location = New-Object System.Drawing.Point(120,0)

$szervergomb = New-Object $ButtonObject
$szervergomb.Text = "mukodtetes"
$szervergomb.AutoSize = $true
$szervergomb.Location = New-Object System.Drawing.Point(0,0)

$Hello.Controls.AddRange(@($szervergomb,$dhcpgomb))

#logic

#beallitja az ipt 192.168.0.224/24-re (otthon is az szval konnyebb xdd)
function bekapcs(){
$IP = "192.168.0.224"
$MaskBits = 24
$Gateway = "192.168.0.1"
$IPType = "IPv4"
$adapter = Get-NetAdapter | ? {$_.Status -eq "up"}
If (($adapter | Get-NetIPConfiguration).IPv4Address.IPAddress) {
 $adapter | Remove-NetIPAddress -AddressFamily $IPType -Confirm:$false
}
If (($adapter | Get-NetIPConfiguration).Ipv4DefaultGateway) {
 $adapter | Remove-NetRoute -AddressFamily $IPType -Confirm:$false
}
$adapter | New-NetIPAddress `
 -AddressFamily $IPType `
 -IPAddress $IP `
 -PrefixLength $MaskBits `
 -DefaultGateway $Gateway

Start-Process -FilePath $dhcppath
 }


 #igazabol csak atrakja dhcpre
 function vissza(){
 $IPType = "IPv4"
$adapter = Get-NetAdapter | ? {$_.Status -eq "up"}
$interface = $adapter | Get-NetIPInterface -AddressFamily $IPType
If ($interface.Dhcp -eq "Disabled") {
 If (($interface | Get-NetIPConfiguration).Ipv4DefaultGateway) {
 $interface | Remove-NetRoute -Confirm:$false
 }
 $interface | Set-NetIPInterface -DHCP Enabled
}
Get-Process | Where {$_.ProcessName -Like "*dhcpsrv*"} | Stop-Process
}

$dhcpgomb.Add_click({vissza})
$szervergomb.Add_click({bekapcs})


$Hello.ShowDialog()
$Hello.Dispose()

