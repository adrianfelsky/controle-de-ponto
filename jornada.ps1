Add-Type -AssemblyName PresentationFramework

# Busca o primeiro horário do dia e soma 7 horas
$boot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
$inicio = (Get-WinEvent -FilterHashtable @{LogName='System'; StartTime=$boot} -Oldest | Where-Object { $_.TimeCreated.Date -eq (Get-Date).Date } | Select-Object -First 1).TimeCreated

if ($inicio) {
    $saida = $inicio.AddHours(7)
    $restante = $saida - (Get-Date)
    $almoco = ([datetime]"12:30:00") - (Get-Date)

    if ($restante.TotalSeconds -gt 0) {
        $textoRestante = $restante.ToString('hh\:mm\:ss')
    } else {
        $textoRestante = "Jornada concluída!"
    }

    if ($almoco.TotalSeconds -gt 0) {
        $textoAlmoco = $almoco.ToString('hh\:mm\:ss')
    } else {
        $textoAlmoco = "Bora almoçar!"
    }

    # Monta o texto e exibe a janela na tela
    $mensagem = "Bom dia!`n`nInicio: $($inicio.ToString('HH:mm:ss'))`nSaida: $($saida.ToString('HH:mm:ss'))`nHoras restantes: $textoRestante`nAlmoco em: $textoAlmoco"
    [System.Windows.MessageBox]::Show($mensagem, "Controle de Jornada", "OK", "Information")
}