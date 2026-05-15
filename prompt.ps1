function prompt {
    # Replace home path with ~
    $currentPath = $ExecutionContext.SessionState.Path.CurrentLocation.ToString()
    $homePath = $HOME.TrimEnd('\')
    if ($currentPath.StartsWith($homePath)) {
        $currentPath = '~' + $currentPath.Substring($homePath.Length)
    }

    Write-Host $currentPath -ForegroundColor Cyan -NoNewline

    # Git status
    $gitCheck = git rev-parse --is-inside-work-tree 2>$null
    if ($gitCheck -eq 'true') {
        $branch = git branch --show-current 2>$null
        if (-not $branch) {
            $branch = git rev-parse --short HEAD 2>$null
        }
        $status = git status --porcelain 2>$null

        $staged     = $false
        $modified   = $false
        $untracked  = $false
        $conflicted = $false

        foreach ($gitLine in $status) {
            if ($gitLine.Length -lt 2) { continue }
            $xi = $gitLine[0]
            $yi = $gitLine[1]

            if (($xi -eq 'U') -or ($yi -eq 'U')) {
                $conflicted = $true
            } elseif ($xi -ne ' ' -and $xi -ne '?') {
                $staged = $true
            }
            if ($yi -ne ' ' -and $yi -ne '?') { $modified = $true }
            if ($xi -eq '?' -and $yi -eq '?') { $untracked = $true }
        }

        if ($conflicted) {
            $branchColor = 'Red'
            $indicator   = ' [x]'
        } elseif ($staged -and $modified) {
            $branchColor = 'Yellow'
            $indicator   = ' [+-]'
        } elseif ($staged) {
            $branchColor = 'Green'
            $indicator   = ' [+]'
        } elseif ($modified) {
            $branchColor = 'Yellow'
            $indicator   = ' [!]'
        } elseif ($untracked) {
            $branchColor = 'DarkCyan'
            $indicator   = ' [?]'
        } else {
            $branchColor = 'Green'
            $indicator   = ''
        }

        Write-Host " git:($branch)" -ForegroundColor $branchColor -NoNewline
        Write-Host $indicator -ForegroundColor $branchColor -NoNewline
    }

    Write-Host ' >' -ForegroundColor Magenta -NoNewline
    return ' '
}