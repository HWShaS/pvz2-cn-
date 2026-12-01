param(
    [ValidatePattern('^[A-Za-z0-9_.:-]+$')]
    [string]$Serial = 'emulator-5554',
    [ValidateRange(0, 10000)]
    [int]$Rounds = 0,
    [switch]$DetectOnly
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$adb = 'D:\leidian\LDPlayer14\adb.exe'
$gamePackage = 'com.popcap.pvz2cthd4399'
Add-Type -AssemblyName System.Drawing

# Sampled button artwork at 1600x900. Each byte stores quantized RGB.
function New-Pattern($X, $Y, $Width, $Height, $Columns, $Rows, $Pixels) {
    @{
        X = $X
        Y = $Y
        Width = $Width
        Height = $Height
        Columns = $Columns
        Rows = $Rows
        Pixels = [Convert]::FromBase64String($Pixels)
    }
}

$patterns = @{
    Lobby = @(
        # 好友、竞技、任务、匹配、军队
        (New-Pattern 343 526 157 78 12 8 'aEAAACAABABAAABkafwA/Pz8kPz8/PwARPywAGRkRPxEZCBt+Pz8ZPxkAPz8/PwgAPn5+fn5hIiI+YRpAPn5APkg+QD5+QBpBPmkKPUg+WT50fkAAPb2pPYAAPaEAKQg')
        (New-Pattern 1135 526 151 82 12 8 'ACD8QAAkQEQA/AAARPz8/EQERIz8/PxE1Pz8/Pxk/PwA/EAAAPn8+AAAZNT8/PxkAPn5+QBk+dT5hPkAKISEhIQAhPWE+YQARPak9fUA9vX2zPYgAAAAqAAgpITIAKj2')
        (New-Pattern 172 802 177 91 12 7 '/0AgIEAgBQD8QEQAAPz8/PxEAPxEiPwAZPwAZGRAAED8/GQAhNT5+fn5ZPlkZPn5APlkhKwAhIT5+fmEBfmEpNGkAKT5RPWkBfbM9vb2APaozPYA')
        (New-Pattern 729 811 171 81 12 7 'QEBARGgAQERoQNhARPzY/GgARPz8RERoZGT8/AAAZPz8ZGRkZGT8/GQArPz4jPxkqITQ+ayE0Pn5rIQArISEhPlkzPWErIT5qKikpKSkqKikqMz2')
        (New-Pattern 1244 810 171 80 12 7 'ZPz8/PywAPz8QPwAiGT8/GhoAPz8RPwAAGSIZGQAIPz8ZPwAAPmE+WQAQPn51PlAAITV+YQAQPn5+fWE+fn5+fn5ZPn1+YT5hKSk9qQgQPak9gD2')
    )
    Selection = @(
        # 开始匹配、选择你的植物
        (New-Pattern 1374 809 211 74 14 7 'a2tra2tra2tra2tra2v///9qRv9qIf//av///0ZGJWYktv9GJf9m//9mAABGRf9JICT//0b/IJL/RkZG/0n/SSQgRv9J//9GRkZG/21G//8A////RUVFRUVFRUVFRUVFRUU=')
        (New-Pattern 394 26 252 43 13 5 'AAAA/yC2AP8AAP9pAAAA//8AJAD//yT/Sf8AAP//AAAA/5L/ACT/Sf8A/wAAJAD/bf9p/wD///8ABAAA/9v/aQA=')
    )
    Battle = @(
        # 正常对局中亮起的投降、举报按钮。结算时两个按钮会变暗。
        (New-Pattern 1512 16 58 59 9 10 'u5p2kv9Jmpp2dnZx///fTXJ2dnZJ///f//92dna2Sf/f/0madna2dnb//yR2dgAAACgAAAB2dv///wD//yRSdv9tkgCS//+adpJt/wAA//t2dnFxdlF2cnZy')
        (New-Pattern 1438 15 57 60 8 9 'u5qamkkkmnZ2dnZIkPhRdlJ2SPxs+E12dgTU1LDUTZp2JEj41NAkdpr/tgC22/9SdtttALb//1JN////tra2dnZ2KXIpKXZ6')
    )
    Surrender = @(
        # 投降弹窗标题和紫色认输按钮
        (New-Pattern 747 241 105 54 12 8 'mJiYmJiYmJiYmJiYmJhw//+YTP+Y//+YmP////+YSCQo/0mYmJgkkkxMSf+Stv+YUP////8sSQQE//8sUCgA//9Qbf//tttQUP8A//+SbVBQkihQUFAoKFAoUFBQUFBQ')
        (New-Pattern 904 613 132 53 12 8 'o8vLy8vLy8vLy8ujy8vLy8vLy8vLy8vLy8vLy8un/2b/y8vLy8vLq8un/9eGy8vLg8vLy6f/p/9ty8uDY2NjY//7Qf8hY2NjYmJiYkJiYmJCYmJiQkJCQkJCQkJCQkJC')
    )
    Result = @(
        # 确认文字与同一按钮的绿色边缘
        (New-Pattern 755 781 94 44 12 8 'FBQUFBQUFBQUFBQUFBQQEP8QFBAQFBQUEBAICAgEEAj/EBAQEBD//yj//wz/EBAQEBD//yj/EAiSCBAQDAzb/0n/DLoI/wwMDAwMDAy2DAQMCAwMDAwMDAwMDAwM')
        (New-Pattern 704 777 42 49 6 8 'FBQUFBQUNBQUFBQUFBAQEBAQEBAQEBAQEBAQEBAQDAwMDAwMDAwMDAwMDAwMDAwM')
    )
    StartTimeout = @(
        # 超时标题、开战失败提示和紫色确定按钮
        (New-Pattern 747 241 105 54 12 8 'mJiYmJiYmJiYmJiYmG0k//+YmCR0mP+YmAAASXAEJEjb//+YmHGS//9MJP//JP+YUP////8EJCj///9QUP////8oBG3/UP9QULZt////LCgotv9QUChQUFAsUFBQUChQ')
        (New-Pattern 512 433 557 38 34 6 'SP//SP/a//////+1////////2v////+2tWz///////ra/7ZISEj///9ISEhI+kj///9I/0hI/2j//0hI//r/SP9I///a2kjW////SLX//0j/////2v9ISEhI/v5IjWyR/0j/SEj//khISP///2z///9Itv///0j/SEj/2v/aSLaR2v/6SEj///9ISNr///9sSEhISEj///9I/0hI/9b//0hIbEj////+////+mz//////0j/////2v//////2v////+2tv////////+N')
        (New-Pattern 731 613 132 53 12 8 'o8vLy8vLy8vLy8ujy8vLy8vLy8vLy8vLy8vLq9f/y///y8vLy8vLq462y///y8vLg8vL/9chy4b/y8uDY2NjYrYhY/9iY2NjYmJiYmJCYmJBYmJiQkJCQkJCQkJC')
    )
    MatchUnavailable = @(
        # 系统提示标题、原匹配无法加载的正文和紫色确定按钮
        (New-Pattern 711 307 188 49 15 7 'mJiYmJiYlJiYmJiYmJiYmNsATP///5j///+YAACYmP//mP+SJJj///9J//8kmP/b//+Y/5j///+YcFCYUAAAAP8E/1D/Sf9QUFBQUCwAtv///zD/2/8w/zAoUFAoUCxQUFAoUChQUFBQ')
        (New-Pattern 534 443 510 69 31 8 'bGza/9r/2v/a+v+x//////+1//+12v/akf/a//+NjZFERP9E//ra2mz/RJG11mz/bP//REjasbX/RP/aRLb//9r/RP////9ERLVERNqR/////0TWSJFE////bEREtv/6/vr/2kja////jUT////////6RP+12v//1v9ESP////////////+2tv/////6/0j//////////////////////////0REtUT///r/sf9E/5H///////////////////////9ISEi2+v///2z/RETa2v//////////////////////trX/REhE////////+kj///////////8=')
        (New-Pattern 724 623 152 45 12 8 'j4tra2tra2tra2tra2tra2dua0Zra2tra2tra0Ul/0lma2trZmZmZiS2Rm1mZmZmRkZGkgCSRv9GRkZGRUVFRdvb/9tFRUVFRUVFRSUgJSUlRUVFRUVFRUVFRUVF')
    )
}

$recoveryDialogs = [ordered]@{
    StartTimeout = @{ Label = '等待开战失败'; X = 797; Y = 639 }
    MatchUnavailable = @{ Label = '原匹配已无法继续加载'; X = 800; Y = 646 }
}

function Write-Status([string]$Message) {
    Write-Host ('[{0:HH:mm:ss}] {1}' -f (Get-Date), $Message)
}

function Get-ScreenFrame {
    $info = [Diagnostics.ProcessStartInfo]::new()
    $info.FileName = $adb
    $info.Arguments = "-s $Serial exec-out screencap -p"
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $process = [Diagnostics.Process]::Start($info)
    $buffer = [IO.MemoryStream]::new()
    try {
        $copy = $process.StandardOutput.BaseStream.CopyToAsync($buffer)
        $stderr = $process.StandardError.ReadToEndAsync()
        if (!$process.WaitForExit(6000)) {
            $process.Kill()
            throw 'ADB 截图超时。'
        }
        [void]$copy.GetAwaiter().GetResult()
        $message = $stderr.GetAwaiter().GetResult()
        if ($process.ExitCode -ne 0 -or $buffer.Length -lt 8) {
            throw "ADB 截图失败。$message"
        }
        $buffer.Position = 0
        $source = [Drawing.Bitmap]::new($buffer)
        try {
            return [Drawing.Bitmap]::new($source)
        } finally {
            $source.Dispose()
        }
    } finally {
        $buffer.Dispose()
        $process.Dispose()
    }
}

function Get-PatternDistance([Drawing.Bitmap]$Frame, $Pattern) {
    $total = 0
    $index = 0
    for ($row = 0; $row -lt $Pattern.Rows; $row++) {
        $y = [int](($Pattern.Y + ($row + 0.5) * $Pattern.Height / $Pattern.Rows) * $Frame.Height / 900)
        for ($column = 0; $column -lt $Pattern.Columns; $column++) {
            $x = [int](($Pattern.X + ($column + 0.5) * $Pattern.Width / $Pattern.Columns) * $Frame.Width / 1600)
            $pixel = $Frame.GetPixel($x, $y)
            $reference = $Pattern.Pixels[$index]
            $total += [Math]::Abs(($pixel.R -shr 5) - ($reference -shr 5))
            $total += [Math]::Abs(($pixel.G -shr 5) - (($reference -shr 2) -band 7))
            $total += [Math]::Abs(($pixel.B -shr 6) - ($reference -band 3))
            $index++
        }
    }
    return $total / (17.0 * $index)
}

function Test-Screen([Drawing.Bitmap]$Frame, [string]$Name) {
    foreach ($pattern in $patterns[$Name]) {
        if ((Get-PatternDistance $Frame $pattern) -gt 0.10) {
            return $false
        }
    }
    return $true
}

function Invoke-Tap([Drawing.Bitmap]$Frame, [int]$X, [int]$Y) {
    $focus = & $adb -s $Serial shell dumpsys activity activities | Select-String 'topResumedActivity'
    if ($LASTEXITCODE -ne 0 -or $focus -notmatch ([regex]::Escape($gamePackage) + '/')) {
        throw '游戏已离开前台，自动操作已停止。'
    }
    $tapX = [int]($X * $Frame.Width / 1600)
    $tapY = [int]($Y * $Frame.Height / 900)
    & $adb -s $Serial shell input tap $tapX $tapY
    if ($LASTEXITCODE -ne 0) {
        throw 'ADB 点击失败。'
    }
}

$lock = $null
$ownsLock = $false
try {
    if (!(Test-Path -LiteralPath $adb -PathType Leaf)) {
        throw "找不到雷电 ADB。$adb"
    }
    if (!$DetectOnly) {
        $lock = [Threading.Mutex]::new($false, "Local\PVZ2Duel-$($Serial -replace '[^A-Za-z0-9_-]', '_')")
        try {
            $ownsLock = $lock.WaitOne(0)
        } catch [Threading.AbandonedMutexException] {
            $ownsLock = $true
        }
        if (!$ownsLock) {
            throw "这个模拟器已有脚本在运行。$Serial"
        }
    }

    if ($DetectOnly) {
        $frame = Get-ScreenFrame
        try {
            foreach ($name in (@('Lobby', 'Selection', 'Battle', 'Surrender', 'Result') + @($recoveryDialogs.Keys))) {
                $distances = foreach ($pattern in $patterns[$name]) {
                    '{0:F3}' -f (Get-PatternDistance $frame $pattern)
                }
                Write-Host ("{0,-10} {1,-5} {2}" -f $name, (Test-Screen $frame $name), ($distances -join ' '))
            }
        } finally {
            $frame.Dispose()
        }
        exit 0
    }

    $runMode = if ($Rounds -eq 0) { '持续循环' } else { "实测 $Rounds 局后退出" }
    Write-Status "$runMode。正在等待 $Serial 的双人对决大厅。按 Ctrl+C 停止。"
    $stage = 'Lobby'
    $deadline = [DateTime]::MaxValue
    $completed = 0
    $confirmTapped = $false
    $lastRecoveryDialog = $null
    $waitingForDevice = $false

    while ($Rounds -eq 0 -or $completed -lt $Rounds) {
        try {
            $frame = Get-ScreenFrame
        } catch {
            if ($deadline -ne [DateTime]::MaxValue) {
                throw
            }
            if (!$waitingForDevice) {
                Write-Status '等待模拟器连接。'
            }
            $waitingForDevice = $true
            Start-Sleep -Seconds 2
            continue
        }

        $waitingForDevice = $false
        try {
            if (($frame.Width * 9) -ne ($frame.Height * 16)) {
                if ($deadline -ne [DateTime]::MaxValue) {
                    throw "画面尺寸变为 $($frame.Width)x$($frame.Height)，自动操作已停止。"
                }
                Start-Sleep -Milliseconds 800
                continue
            }

            $dialog = $null
            foreach ($name in $recoveryDialogs.Keys) {
                if (Test-Screen $frame $name) {
                    $dialog = $name
                    break
                }
            }
            if ($dialog -and $dialog -ne $lastRecoveryDialog) {
                $target = $recoveryDialogs[$dialog]
                $stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
                $capturePath = Join-Path ([IO.Path]::GetTempPath()) "PVZ2-duel-$dialog-$stamp-$PID.png"
                $frame.Save($capturePath, [Drawing.Imaging.ImageFormat]::Png)
                Write-Status "检测到$($target.Label)，已截图 $capturePath"
                Invoke-Tap $frame $target.X $target.Y
                Write-Status '已点紫色确定，等待返回双人大厅或选卡页。'
                $lastRecoveryDialog = $dialog
                $stage = 'Recovery'
                $deadline = [DateTime]::UtcNow.AddSeconds(25)
                continue
            }

            switch ($stage) {
                'Recovery' {
                    if (Test-Screen $frame 'Lobby') {
                        Write-Status '已回到双人大厅，重新匹配。'
                        $lastRecoveryDialog = $null
                        $stage = 'Lobby'
                        $deadline = [DateTime]::MaxValue
                    } elseif (Test-Screen $frame 'Selection') {
                        Write-Status '已回到选卡页，重新匹配。'
                        $lastRecoveryDialog = $null
                        $stage = 'Selection'
                        $deadline = [DateTime]::UtcNow.AddSeconds(12)
                    }
                }
                'Lobby' {
                    if (Test-Screen $frame 'Lobby') {
                        Invoke-Tap $frame 1210 565
                        Write-Status "第 $($completed + 1) 局，点击竞技。"
                        $stage = 'Selection'
                        $deadline = [DateTime]::UtcNow.AddSeconds(12)
                    }
                }
                'Selection' {
                    if (Test-Screen $frame 'Selection') {
                        Invoke-Tap $frame 1482 847
                        Write-Status '开始匹配。'
                        $stage = 'Battle'
                        $deadline = [DateTime]::UtcNow.AddSeconds(120)
                    }
                }
                'Battle' {
                    if (Test-Screen $frame 'Battle') {
                        Invoke-Tap $frame 1541 46
                        Write-Status '点击右上角投降。'
                        $stage = 'Surrender'
                        $confirmTapped = $false
                        $deadline = [DateTime]::UtcNow.AddSeconds(12)
                    }
                }
                'Surrender' {
                    if (Test-Screen $frame 'Surrender') {
                        Invoke-Tap $frame 971 639
                        Write-Status '点击紫色认输。'
                        $stage = 'Result'
                        $deadline = [DateTime]::UtcNow.AddSeconds(25)
                    } elseif ((Test-Screen $frame 'Result') -or (Test-Screen $frame 'Lobby')) {
                        Write-Status '对局已结束，进入结算流程。'
                        $stage = 'Result'
                        $deadline = [DateTime]::UtcNow.AddSeconds(25)
                    }
                }
                'Result' {
                    if (Test-Screen $frame 'Lobby') {
                        $completed++
                        Write-Status "已完成 $completed 局，回到大厅。"
                        $stage = 'Lobby'
                        $deadline = [DateTime]::MaxValue
                    } elseif (!$confirmTapped -and (Test-Screen $frame 'Result')) {
                        Invoke-Tap $frame 803 803
                        $confirmTapped = $true
                        Write-Status '确认结算。'
                    }
                }
            }

            if ([DateTime]::UtcNow -gt $deadline) {
                $debugPath = Join-Path ([IO.Path]::GetTempPath()) "PVZ2-duel-$PID.png"
                $frame.Save($debugPath, [Drawing.Imaging.ImageFormat]::Png)
                $expectedScreens = if ($stage -eq 'Recovery') { 'Lobby', 'Selection' } else { $stage }
                $scores = foreach ($expectedScreen in $expectedScreens) {
                    $distances = foreach ($pattern in $patterns[$expectedScreen]) {
                        '{0:F3}' -f (Get-PatternDistance $frame $pattern)
                    }
                    "$expectedScreen=$($distances -join ' / ')"
                }
                throw "等待 $stage 超时，已停止点击。识别差异 $($scores -join '，')，每项须不超过 0.100。现场截图 $debugPath"
            }
        } finally {
            $frame.Dispose()
        }
        if ($deadline -eq [DateTime]::MaxValue -and $stage -eq 'Lobby') {
            Start-Sleep -Milliseconds 650
        } else {
            Start-Sleep -Milliseconds 300
        }
    }
    Write-Status "实测已结束，共完成 $completed 局。"
} catch {
    Write-Status $_.Exception.Message
    exit 1
} finally {
    if ($null -ne $lock) {
        if ($ownsLock) {
            $lock.ReleaseMutex()
        }
        $lock.Dispose()
    }
}
