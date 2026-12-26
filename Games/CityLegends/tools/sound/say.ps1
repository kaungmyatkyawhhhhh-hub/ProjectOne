param($dir)
Add-Type -AssemblyName System.Speech
$s = New-Object System.Speech.Synthesis.SpeechSynthesizer
$s.Rate = 1
$f = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(44100, [System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen, [System.Speech.AudioFormat.AudioChannel]::Mono)
foreach ($n in 1..25) { $s.SetOutputToWaveFile("$dir\pair_$n.wav", $f); $s.Speak("Pair $n.") }
foreach ($l in 'A','B') { $s.SetOutputToWaveFile("$dir\sound_$l.wav", $f); $s.Speak("Sound $l.") }
$s.Dispose()
