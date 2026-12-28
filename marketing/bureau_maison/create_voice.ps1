$ErrorActionPreference = 'Stop'
$wiggleSpeaker = New-Object -ComObject SAPI.SpVoice
$wiggleToken = New-Object -ComObject SAPI.SpObjectToken
$wiggleToken.SetId('HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Speech_OneCore\Voices\Tokens\MSTTS_V110_frFR_JulieM')
$wiggleSpeaker.Voice = $wiggleToken
$wiggleSpeaker.Rate = 1
$wiggleScenes = Get-Content -Raw -Encoding UTF8 "$PSScriptRoot\scenes.json" | ConvertFrom-Json
for ($wiggleIndex=0; $wiggleIndex -lt $wiggleScenes.Count; $wiggleIndex++) {
 $wiggleStream = New-Object -ComObject SAPI.SpFileStream
 $wiggleStream.Open("$PSScriptRoot\voice_$wiggleIndex.wav",3)
 $wiggleSpeaker.AudioOutputStream = $wiggleStream
 [void]$wiggleSpeaker.Speak($wiggleScenes[$wiggleIndex].voice)
 $wiggleStream.Close()
}
