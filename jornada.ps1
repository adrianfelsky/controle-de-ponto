Add-Type -AssemblyName PresentationFramework

# Busca o primeiro horário do dia
$boot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
$inicio = (Get-WinEvent -FilterHashtable @{LogName='System'; StartTime=$boot} -Oldest |
    Where-Object { $_.TimeCreated.Date -eq (Get-Date).Date } |
    Select-Object -First 1).TimeCreated

if (-not $inicio) {
    [System.Windows.MessageBox]::Show("Não foi possível encontrar o horário de início de hoje.", "Controle de Jornada")
    exit
}

$saida = $inicio.AddHours(7)
$horaAlmoco = [datetime]::Today.AddHours(12).AddMinutes(30)

# Interface da janela (WPF)
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        Title="Controle de Jornada" Height="220" Width="320"
        WindowStartupLocation="CenterScreen" ResizeMode="NoResize" Topmost="False">
    <StackPanel Margin="20" VerticalAlignment="Center">
        <TextBlock Text="Bom dia!" FontSize="16" FontWeight="Bold" Margin="0,0,0,10"/>
        <TextBlock Name="txtInicio" FontSize="14" Margin="0,2"/>
        <TextBlock Name="txtSaida" FontSize="14" Margin="0,2"/>
        <TextBlock Name="txtRestante" FontSize="14" FontWeight="SemiBold" Margin="0,8,0,2"/>
        <TextBlock Name="txtAlmoco" FontSize="14" Margin="0,2"/>
    </StackPanel>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

# Conecta os textos do XAML a variáveis
$txtInicio   = $window.FindName("txtInicio")
$txtSaida    = $window.FindName("txtSaida")
$txtRestante = $window.FindName("txtRestante")
$txtAlmoco   = $window.FindName("txtAlmoco")

$txtInicio.Text = "Início: $($inicio.ToString('HH:mm:ss'))"
$txtSaida.Text  = "Saída: $($saida.ToString('HH:mm:ss'))"

# Função que atualiza os contadores
$atualizar = {
    $agora = Get-Date

    # Tempo restante de jornada
    $restante = $saida - $agora
    if ($restante.TotalSeconds -gt 0) {
        $txtRestante.Text = "Horas restantes: $($restante.ToString('hh\:mm\:ss'))"
    } else {
        $txtRestante.Text = "Horas restantes: Jornada concluída!"
    }

    # Tempo restante pro almoço
    $almoco = $horaAlmoco - $agora
    if ($almoco.TotalSeconds -gt 0) {
        $txtAlmoco.Text = "Almoço: $($almoco.ToString('hh\:mm\:ss'))"
    } elseif ($almoco.TotalSeconds -gt -3600) {
        $txtAlmoco.Text = "Almoço: Bora almoçar!"
    } else {
        $txtAlmoco.Text = "Almoço: Comeu bem?"
    }
}

# Executa uma vez logo ao abrir para não piscar vazio
& $atualizar

# Timer que dispara a cada 1 segundo
$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromSeconds(1)
$timer.Add_Tick($atualizar)
$timer.Start()

# Para o timer quando fechar a janela
$window.Add_Closed({ $timer.Stop() })

$window.ShowDialog() | Out-Null