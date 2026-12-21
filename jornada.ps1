Add-Type -AssemblyName PresentationFramework

# Garante que só vai rodar uma vez por dia (cria um controle temporário)
$arquivoControle = "$env:TEMP\controle_horario_saida.txt"
$hoje = (Get-Date).ToString("yyyy-MM-dd")

if (Test-Path $arquivoControle) {
    if ((Get-Content $arquivoControle) -eq $hoje) {
        exit
    }
}

# Busca o primeiro horário do dia e soma 7 horas
$boot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
$inicio = (Get-WinEvent -FilterHashtable @{LogName='System'; StartTime=$boot} -Oldest | Where-Object { $_.TimeCreated.Date -eq (Get-Date).Date } | Select-Object -First 1).TimeCreated

if ($inicio) {
    $saida = $inicio.AddHours(7)

    # Salva a data de hoje para não repetir o aviso ao desbloquear a tela depois
    Set-Content -Path $arquivoControle -Value $hoje
    
    # Monta o texto e exibe a janela na tela
    $mensagem = "Bom dia!`n`nInicio: $($inicio.ToString('HH:mm:ss'))`nSaida: $($saida.ToString('HH:mm:ss'))"
    [System.Windows.MessageBox]::Show($mensagem, "Controle de Jornada", "OK", "Information")
}
