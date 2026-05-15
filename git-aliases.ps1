# oh-my-zsh git plugin compatible aliases for PowerShell

function Get-GitCurrentBranch {
	$branch = git branch --show-current 2>$null
	if ($LASTEXITCODE -eq 0) { return $branch.Trim() }
	return $null
}

function Get-GitDevelopBranch {
	foreach ($branch in @('dev', 'devel', 'develop', 'development')) {
		git show-ref -q --verify "refs/heads/$branch" 2>$null | Out-Null
		if ($LASTEXITCODE -eq 0) { return $branch }
	}
	return 'develop'
}

function Get-GitMainBranch {
	$refs = @(
		'refs/heads/main',
		'refs/heads/trunk',
		'refs/heads/mainline',
		'refs/heads/default',
		'refs/heads/stable',
		'refs/heads/master',
		'refs/remotes/origin/main',
		'refs/remotes/origin/trunk',
		'refs/remotes/origin/mainline',
		'refs/remotes/origin/default',
		'refs/remotes/origin/stable',
		'refs/remotes/origin/master',
		'refs/remotes/upstream/main',
		'refs/remotes/upstream/trunk',
		'refs/remotes/upstream/mainline',
		'refs/remotes/upstream/default',
		'refs/remotes/upstream/stable',
		'refs/remotes/upstream/master'
	)

	foreach ($ref in $refs) {
		git show-ref -q --verify $ref 2>$null | Out-Null
		if ($LASTEXITCODE -eq 0) {
			return ($ref.Split('/') | Select-Object -Last 1)
		}
	}

	foreach ($remote in @('origin', 'upstream')) {
		$headRef = git rev-parse --abbrev-ref "$remote/HEAD" 2>$null
		if ($LASTEXITCODE -eq 0 -and $headRef -like "$remote/*") {
			return $headRef.Substring($remote.Length + 1)
		}
	}

	return 'master'
}

function git_develop_branch { Get-GitDevelopBranch }
function git_main_branch { Get-GitMainBranch }

function Register-GitAlias {
	param(
		[Parameter(Mandatory = $true)]
		[string]$Name,

		[Parameter(Mandatory = $true)]
		[string[]]$GitArgs
	)

	$scriptBlock = {
		& git @GitArgs @args
	}.GetNewClosure()

	Remove-Item -Path ("Alias:global:" + $Name) -Force -ErrorAction Ignore
	Remove-Item -Path ("Alias:" + $Name) -Force -ErrorAction Ignore
	Set-Item -Path ("Function:global:" + $Name) -Value $scriptBlock -Force
}

foreach ($name in @('gc', 'gl', 'gcm', 'gcs', 'gp', 'gm', 'gr')) {
	Remove-Item -Path ("Alias:" + $name) -Force -ErrorAction Ignore
}

foreach ($name in @('g', 'grt', 'ggpur', 'ggsup', 'gcd', 'gcm', 'gdct', 'gfa', 'gbg', 'gbgd', 'gbgD', 'gignored', 'gfg', 'gms', 'gmff', 'gmom', 'gmum', 'gprom', 'gpromi', 'gprum', 'gprumi', 'ggpull', 'gluc', 'glum', 'gpf', 'gpsup', 'gpsupf', 'gpoat', 'ggpush', 'grbd', 'grbm', 'grbom', 'grbum', 'gpristine', 'gwipe', 'groh', 'gunwip', 'git-svn-dcommit-push', 'gswd', 'gswm', 'gtv', 'gtl', 'gk', 'gke', 'gsta', 'gstu', 'ggp', 'ggl', 'ggu', 'ggf', 'ggfl')) {
	Remove-Item -Path ("Alias:" + $name) -Force -ErrorAction Ignore
}

function g { git @args }
function grt {
	$root = git rev-parse --show-toplevel 2>$null
	if ([string]::IsNullOrWhiteSpace($root)) { Set-Location .; return }
	Set-Location $root
}
function ggpur { ggu @args }
function ggsup { git branch --set-upstream-to=("origin/{0}" -f (Get-GitCurrentBranch)) }
function gcd { git checkout (Get-GitDevelopBranch) @args }
function gcm { git checkout (Get-GitMainBranch) @args }
function gdct { git describe --tags (git rev-list --tags --max-count=1) }
function gfa { git fetch --all --tags --prune --jobs=10 @args }
function gbg { git branch -vv | Select-String ': gone\]' }
function gbgd {
	git branch --no-color -vv |
		Select-String ': gone\]' |
		ForEach-Object { ($_ -replace '^\*?\s*', '').Split(' ', 2)[0] } |
		Where-Object { -not [string]::IsNullOrWhiteSpace($_) } |
		ForEach-Object { git branch -d $_ }
}
function gbgD {
	git branch --no-color -vv |
		Select-String ': gone\]' |
		ForEach-Object { ($_ -replace '^\*?\s*', '').Split(' ', 2)[0] } |
		Where-Object { -not [string]::IsNullOrWhiteSpace($_) } |
		ForEach-Object { git branch -D $_ }
}
function gignored { git ls-files -v | Select-String '^[a-z]' }
function gfg { param([string]$Pattern) git ls-files | Select-String $Pattern }
function gms {
	param([Parameter(ValueFromRemainingArguments = $true)][string[]]$ExtraArgs)
	git merge --squash @ExtraArgs
}
function gmff {
	param([Parameter(ValueFromRemainingArguments = $true)][string[]]$ExtraArgs)
	git merge --ff-only @ExtraArgs
}
function gmom { git merge ("origin/{0}" -f (Get-GitMainBranch)) @args }
function gmum { git merge ("upstream/{0}" -f (Get-GitMainBranch)) @args }
function gprom { git pull --rebase origin (Get-GitMainBranch) @args }
function gpromi { git pull --rebase=interactive origin (Get-GitMainBranch) @args }
function gprum { git pull --rebase upstream (Get-GitMainBranch) @args }
function gprumi { git pull --rebase=interactive upstream (Get-GitMainBranch) @args }
function ggpull { git pull origin (Get-GitCurrentBranch) @args }
function gluc { git pull upstream (Get-GitCurrentBranch) @args }
function glum { git pull upstream (Get-GitMainBranch) @args }
function gpf { git push --force-with-lease @args }
function gpsup { git push --set-upstream origin (Get-GitCurrentBranch) @args }
function gpsupf { git push --set-upstream origin (Get-GitCurrentBranch) --force-with-lease @args }
function gpoat { git push origin --all; git push origin --tags }
function ggpush { git push origin (Get-GitCurrentBranch) @args }
function grbd { git rebase (Get-GitDevelopBranch) @args }
function grbm { git rebase (Get-GitMainBranch) @args }
function grbom { git rebase ("origin/{0}" -f (Get-GitMainBranch)) @args }
function grbum { git rebase ("upstream/{0}" -f (Get-GitMainBranch)) @args }
function gpristine { git reset --hard; git clean --force -dfx }
function gwipe { git reset --hard; git clean --force -df }
function groh { git reset ("origin/{0}" -f (Get-GitCurrentBranch)) --hard }
function gunwip {
	$subject = git rev-list --max-count=1 --format='%s' HEAD 2>$null
	if ($subject -match '--wip--') { git reset HEAD~1 }
}
function git-svn-dcommit-push { git svn dcommit; git push github ((Get-GitMainBranch) + ':svntrunk') }
function gswd { git switch (Get-GitDevelopBranch) @args }
function gswm { git switch (Get-GitMainBranch) @args }
function gtv { git tag | Sort-Object { [version]($_ -replace '[^0-9\.]', '') } }
function gtl {
	param([string]$Prefix = '')
	git tag --sort=-v:refname -n --list "${Prefix}*"
}
function gk { Start-Process gitk -ArgumentList @('--all', '--branches') }
function gke {
	$hashes = @(git log --walk-reflogs --pretty=%h)
	Start-Process gitk -ArgumentList (@('--all') + $hashes)
}
function gsta { git stash push @args }
function gstu { gsta --include-untracked @args }

function _git_log_prettily {
	param([string]$Pretty)
	if (-not [string]::IsNullOrWhiteSpace($Pretty)) {
		git log --pretty=$Pretty
	}
}

function glp { _git_log_prettily @args }

function gdnolock {
	git diff @args ':(exclude)package-lock.json' ':(exclude)*.lock'
}

function gdv {
	git diff -w @args | Out-Host
}

function gbda {
	$main = Get-GitMainBranch
	$develop = Get-GitDevelopBranch
	git branch --no-color --merged |
		ForEach-Object { $_.Trim() -replace '^\*\s*', '' } |
		Where-Object {
			$_ -and $_ -ne $main -and $_ -ne $develop
		} |
		ForEach-Object { git branch --delete $_ 2>$null }
}

function gbds {
	$defaultBranch = Get-GitMainBranch
	$heads = git for-each-ref refs/heads/ --format=%(refname:short)
	foreach ($branch in $heads) {
		if ($branch -eq $defaultBranch) { continue }
		$mergeBase = git merge-base $defaultBranch $branch
		if ($LASTEXITCODE -ne 0) { continue }
		$tree = git rev-parse "$branch^`{tree`}"
		if ($LASTEXITCODE -ne 0) { continue }
		$commit = git commit-tree $tree -p $mergeBase -m _
		if ($LASTEXITCODE -ne 0) { continue }
		$cherry = git cherry $defaultBranch $commit
		if ($cherry -like '-*') {
			git branch -D $branch
		}
	}
}

function grename {
	param(
		[string]$OldBranch,
		[string]$NewBranch
	)

	if ([string]::IsNullOrWhiteSpace($OldBranch) -or [string]::IsNullOrWhiteSpace($NewBranch)) {
		Write-Host 'Usage: grename old_branch new_branch'
		return
	}

	git branch -m $OldBranch $NewBranch
	if ($LASTEXITCODE -eq 0) {
		git push origin ":$OldBranch"
		if ($LASTEXITCODE -eq 0) {
			git push --set-upstream origin $NewBranch
		}
	}
}

function ggpnp {
	if ($args.Count -eq 0) {
		ggl
		if ($LASTEXITCODE -eq 0) { ggp }
		return
	}

	ggl @args
	if ($LASTEXITCODE -eq 0) { ggp @args }
}

function gwip {
	git add -A
	$deleted = @(git ls-files --deleted)
	if ($deleted.Count -gt 0) {
		git rm @deleted 2>$null
	}
	git commit --no-verify --no-gpg-sign --message '--wip-- [skip ci]'
}

function work_in_progress {
	$subject = git log -n 1 --pretty=%s 2>$null
	if ($subject -match '--wip--') {
		'WIP!!'
	}
}

function gunwipall {
	$target = git log --grep='--wip--' --invert-grep --max-count=1 --format=format:%H
	if ([string]::IsNullOrWhiteSpace($target)) { return }
	$head = git rev-parse HEAD
	if ($target.Trim() -ne $head.Trim()) {
		git reset $target.Trim()
	}
}

function gccd {
	param([Parameter(ValueFromRemainingArguments = $true)][string[]]$CloneArgs)

	if ($CloneArgs.Count -eq 0) {
		Write-Host 'Usage: gccd <git clone args>'
		return
	}

	git clone --recurse-submodules @CloneArgs
	if ($LASTEXITCODE -ne 0) { return }

	$dest = $CloneArgs[-1]
	if ([string]::IsNullOrWhiteSpace($dest)) { return }
	if ($dest -match '^(https?|ssh|git|ftp)://|.+@.+:.+') {
		$repoName = [System.IO.Path]::GetFileNameWithoutExtension($dest)
		if (Test-Path $repoName) { Set-Location $repoName }
		return
	}

	if (Test-Path $dest) { Set-Location $dest }
}

function ggp {
	param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Args)
	if ($Args.Count -gt 1) { git push origin @Args; return }
	$branch = if ($Args.Count -eq 1) { $Args[0] } else { Get-GitCurrentBranch }
	git push origin $branch
}

function ggl {
	param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Args)
	if ($Args.Count -gt 1) { git pull origin @Args; return }
	$branch = if ($Args.Count -eq 1) { $Args[0] } else { Get-GitCurrentBranch }
	git pull origin $branch
}

function ggu {
	param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Args)
	$branch = if ($Args.Count -eq 1) { $Args[0] } else { Get-GitCurrentBranch }
	git pull --rebase origin $branch
}

function ggf {
	param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Args)
	$branch = if ($Args.Count -eq 1) { $Args[0] } else { Get-GitCurrentBranch }
	git push --force origin $branch
}

function ggfl {
	param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Args)
	$branch = if ($Args.Count -eq 1) { $Args[0] } else { Get-GitCurrentBranch }
	git push --force-with-lease origin $branch
}

Register-GitAlias -Name 'ga' -GitArgs @('add')
Register-GitAlias -Name 'gaa' -GitArgs @('add', '--all')
Register-GitAlias -Name 'gapa' -GitArgs @('add', '--patch')
Register-GitAlias -Name 'gau' -GitArgs @('add', '--update')
Register-GitAlias -Name 'gav' -GitArgs @('add', '--verbose')
Register-GitAlias -Name 'gam' -GitArgs @('am')
Register-GitAlias -Name 'gama' -GitArgs @('am', '--abort')
Register-GitAlias -Name 'gamc' -GitArgs @('am', '--continue')
Register-GitAlias -Name 'gamscp' -GitArgs @('am', '--show-current-patch')
Register-GitAlias -Name 'gams' -GitArgs @('am', '--skip')
Register-GitAlias -Name 'gap' -GitArgs @('apply')
Register-GitAlias -Name 'gapt' -GitArgs @('apply', '--3way')
Register-GitAlias -Name 'gbs' -GitArgs @('bisect')
Register-GitAlias -Name 'gbsb' -GitArgs @('bisect', 'bad')
Register-GitAlias -Name 'gbsg' -GitArgs @('bisect', 'good')
Register-GitAlias -Name 'gbsn' -GitArgs @('bisect', 'new')
Register-GitAlias -Name 'gbso' -GitArgs @('bisect', 'old')
Register-GitAlias -Name 'gbsr' -GitArgs @('bisect', 'reset')
Register-GitAlias -Name 'gbss' -GitArgs @('bisect', 'start')
Register-GitAlias -Name 'gbl' -GitArgs @('blame', '-w')
Register-GitAlias -Name 'gb' -GitArgs @('branch')
Register-GitAlias -Name 'gba' -GitArgs @('branch', '--all')
Register-GitAlias -Name 'gbd' -GitArgs @('branch', '--delete')
Register-GitAlias -Name 'gbD' -GitArgs @('branch', '--delete', '--force')
Register-GitAlias -Name 'gbm' -GitArgs @('branch', '--move')
Register-GitAlias -Name 'gbnm' -GitArgs @('branch', '--no-merged')
Register-GitAlias -Name 'gbr' -GitArgs @('branch', '--remote')
Register-GitAlias -Name 'gco' -GitArgs @('checkout')
Register-GitAlias -Name 'gcor' -GitArgs @('checkout', '--recurse-submodules')
Register-GitAlias -Name 'gcb' -GitArgs @('checkout', '-b')
Register-GitAlias -Name 'gcB' -GitArgs @('checkout', '-B')
Register-GitAlias -Name 'gcp' -GitArgs @('cherry-pick')
Register-GitAlias -Name 'gcpa' -GitArgs @('cherry-pick', '--abort')
Register-GitAlias -Name 'gcpc' -GitArgs @('cherry-pick', '--continue')
Register-GitAlias -Name 'gclean' -GitArgs @('clean', '--interactive', '-d')
Register-GitAlias -Name 'gcl' -GitArgs @('clone', '--recurse-submodules')
Register-GitAlias -Name 'gclf' -GitArgs @('clone', '--recursive', '--shallow-submodules', '--filter=blob:none', '--also-filter-submodules')
Register-GitAlias -Name 'gcam' -GitArgs @('commit', '--all', '--message')
Register-GitAlias -Name 'gcas' -GitArgs @('commit', '--all', '--signoff')
Register-GitAlias -Name 'gcasm' -GitArgs @('commit', '--all', '--signoff', '--message')
Register-GitAlias -Name 'gcs' -GitArgs @('commit', '--gpg-sign')
Register-GitAlias -Name 'gcss' -GitArgs @('commit', '--gpg-sign', '--signoff')
Register-GitAlias -Name 'gcssm' -GitArgs @('commit', '--gpg-sign', '--signoff', '--message')
Register-GitAlias -Name 'gcmsg' -GitArgs @('commit', '--message')
Register-GitAlias -Name 'gcsm' -GitArgs @('commit', '--signoff', '--message')
Register-GitAlias -Name 'gc' -GitArgs @('commit', '--verbose')
Register-GitAlias -Name 'gca' -GitArgs @('commit', '--verbose', '--all')
Register-GitAlias -Name 'gcn' -GitArgs @('commit', '--verbose', '--no-edit')
Register-GitAlias -Name 'gcf' -GitArgs @('config', '--list')
Register-GitAlias -Name 'gcfu' -GitArgs @('commit', '--fixup')
Register-GitAlias -Name 'gd' -GitArgs @('diff')
Register-GitAlias -Name 'gdca' -GitArgs @('diff', '--cached')
Register-GitAlias -Name 'gdcw' -GitArgs @('diff', '--cached', '--word-diff')
Register-GitAlias -Name 'gds' -GitArgs @('diff', '--staged')
Register-GitAlias -Name 'gdw' -GitArgs @('diff', '--word-diff')
Register-GitAlias -Name 'gdup' -GitArgs @('diff', '@{upstream}')
Register-GitAlias -Name 'gdt' -GitArgs @('diff-tree', '--no-commit-id', '--name-only', '-r')
Register-GitAlias -Name 'gf' -GitArgs @('fetch')
Register-GitAlias -Name 'gfo' -GitArgs @('fetch', 'origin')
Register-GitAlias -Name 'gg' -GitArgs @('gui', 'citool')
Register-GitAlias -Name 'gga' -GitArgs @('gui', 'citool', '--amend')
Register-GitAlias -Name 'ghh' -GitArgs @('help')
Register-GitAlias -Name 'glgg' -GitArgs @('log', '--graph')
Register-GitAlias -Name 'glgga' -GitArgs @('log', '--graph', '--decorate', '--all')
Register-GitAlias -Name 'glgm' -GitArgs @('log', '--graph', '--max-count=10')
Register-GitAlias -Name 'glod' -GitArgs @('log', '--graph', '--pretty=%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset')
Register-GitAlias -Name 'glods' -GitArgs @('log', '--graph', '--pretty=%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset', '--date=short')
Register-GitAlias -Name 'glol' -GitArgs @('log', '--graph', '--pretty=%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset')
Register-GitAlias -Name 'glola' -GitArgs @('log', '--graph', '--pretty=%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset', '--all')
Register-GitAlias -Name 'glols' -GitArgs @('log', '--graph', '--pretty=%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset', '--stat')
Register-GitAlias -Name 'glo' -GitArgs @('log', '--oneline', '--decorate')
Register-GitAlias -Name 'glog' -GitArgs @('log', '--oneline', '--decorate', '--graph')
Register-GitAlias -Name 'gloga' -GitArgs @('log', '--oneline', '--decorate', '--graph', '--all')
Register-GitAlias -Name 'glg' -GitArgs @('log', '--stat')
Register-GitAlias -Name 'glgp' -GitArgs @('log', '--stat', '--patch')
Register-GitAlias -Name 'gm' -GitArgs @('merge')
Register-GitAlias -Name 'gma' -GitArgs @('merge', '--abort')
Register-GitAlias -Name 'gmc' -GitArgs @('merge', '--continue')
Register-GitAlias -Name 'gmtl' -GitArgs @('mergetool', '--no-prompt')
Register-GitAlias -Name 'gmtlvim' -GitArgs @('mergetool', '--no-prompt', '--tool=vimdiff')
Register-GitAlias -Name 'gl' -GitArgs @('pull')
Register-GitAlias -Name 'gpr' -GitArgs @('pull', '--rebase')
Register-GitAlias -Name 'gprv' -GitArgs @('pull', '--rebase', '-v')
Register-GitAlias -Name 'gpra' -GitArgs @('pull', '--rebase', '--autostash')
Register-GitAlias -Name 'gprav' -GitArgs @('pull', '--rebase', '--autostash', '-v')
Register-GitAlias -Name 'gp' -GitArgs @('push')
Register-GitAlias -Name 'gpd' -GitArgs @('push', '--dry-run')
Register-GitAlias -Name 'gpv' -GitArgs @('push', '--verbose')
Register-GitAlias -Name 'gpod' -GitArgs @('push', 'origin', '--delete')
Register-GitAlias -Name 'gpu' -GitArgs @('push', 'upstream')
Register-GitAlias -Name 'grb' -GitArgs @('rebase')
Register-GitAlias -Name 'grba' -GitArgs @('rebase', '--abort')
Register-GitAlias -Name 'grbc' -GitArgs @('rebase', '--continue')
Register-GitAlias -Name 'grbi' -GitArgs @('rebase', '--interactive')
Register-GitAlias -Name 'grbo' -GitArgs @('rebase', '--onto')
Register-GitAlias -Name 'grbs' -GitArgs @('rebase', '--skip')
Register-GitAlias -Name 'grf' -GitArgs @('reflog')
Register-GitAlias -Name 'gr' -GitArgs @('remote')
Register-GitAlias -Name 'grv' -GitArgs @('remote', '--verbose')
Register-GitAlias -Name 'gra' -GitArgs @('remote', 'add')
Register-GitAlias -Name 'grrm' -GitArgs @('remote', 'remove')
Register-GitAlias -Name 'grmv' -GitArgs @('remote', 'rename')
Register-GitAlias -Name 'grset' -GitArgs @('remote', 'set-url')
Register-GitAlias -Name 'grup' -GitArgs @('remote', 'update')
Register-GitAlias -Name 'grh' -GitArgs @('reset')
Register-GitAlias -Name 'gru' -GitArgs @('reset', '--')
Register-GitAlias -Name 'grhh' -GitArgs @('reset', '--hard')
Register-GitAlias -Name 'grhk' -GitArgs @('reset', '--keep')
Register-GitAlias -Name 'grhs' -GitArgs @('reset', '--soft')
Register-GitAlias -Name 'grs' -GitArgs @('restore')
Register-GitAlias -Name 'grss' -GitArgs @('restore', '--source')
Register-GitAlias -Name 'grst' -GitArgs @('restore', '--staged')
Register-GitAlias -Name 'grev' -GitArgs @('revert')
Register-GitAlias -Name 'greva' -GitArgs @('revert', '--abort')
Register-GitAlias -Name 'grevc' -GitArgs @('revert', '--continue')
Register-GitAlias -Name 'grm' -GitArgs @('rm')
Register-GitAlias -Name 'grmc' -GitArgs @('rm', '--cached')
Register-GitAlias -Name 'gcount' -GitArgs @('shortlog', '--summary', '--numbered')
Register-GitAlias -Name 'gsh' -GitArgs @('show')
Register-GitAlias -Name 'gsps' -GitArgs @('show', '--pretty=short', '--show-signature')
Register-GitAlias -Name 'gstall' -GitArgs @('stash', '--all')
Register-GitAlias -Name 'gstaa' -GitArgs @('stash', 'apply')
Register-GitAlias -Name 'gstc' -GitArgs @('stash', 'clear')
Register-GitAlias -Name 'gstd' -GitArgs @('stash', 'drop')
Register-GitAlias -Name 'gstl' -GitArgs @('stash', 'list')
Register-GitAlias -Name 'gstp' -GitArgs @('stash', 'pop')
Register-GitAlias -Name 'gsts' -GitArgs @('stash', 'show', '--patch')
Register-GitAlias -Name 'gst' -GitArgs @('status')
Register-GitAlias -Name 'gss' -GitArgs @('status', '--short')
Register-GitAlias -Name 'gsb' -GitArgs @('status', '--short', '--branch')
Register-GitAlias -Name 'gsi' -GitArgs @('submodule', 'init')
Register-GitAlias -Name 'gsu' -GitArgs @('submodule', 'update')
Register-GitAlias -Name 'gsd' -GitArgs @('svn', 'dcommit')
Register-GitAlias -Name 'gsr' -GitArgs @('svn', 'rebase')
Register-GitAlias -Name 'gsw' -GitArgs @('switch')
Register-GitAlias -Name 'gswc' -GitArgs @('switch', '--create')
Register-GitAlias -Name 'gta' -GitArgs @('tag', '--annotate')
Register-GitAlias -Name 'gts' -GitArgs @('tag', '--sign')
Register-GitAlias -Name 'gignore' -GitArgs @('update-index', '--assume-unchanged')
Register-GitAlias -Name 'gunignore' -GitArgs @('update-index', '--no-assume-unchanged')
Register-GitAlias -Name 'gwch' -GitArgs @('log', '--patch', '--abbrev-commit', '--pretty=medium', '--raw')
Register-GitAlias -Name 'gwt' -GitArgs @('worktree')
Register-GitAlias -Name 'gwta' -GitArgs @('worktree', 'add')
Register-GitAlias -Name 'gwtls' -GitArgs @('worktree', 'list')
Register-GitAlias -Name 'gwtmv' -GitArgs @('worktree', 'move')
Register-GitAlias -Name 'gwtrm' -GitArgs @('worktree', 'remove')

Register-GitAlias -Name 'gc!' -GitArgs @('commit', '--verbose', '--amend')
Register-GitAlias -Name 'gca!' -GitArgs @('commit', '--verbose', '--all', '--amend')
Register-GitAlias -Name 'gcan!' -GitArgs @('commit', '--verbose', '--all', '--no-edit', '--amend')
Register-GitAlias -Name 'gcans!' -GitArgs @('commit', '--verbose', '--all', '--signoff', '--no-edit', '--amend')
Register-GitAlias -Name 'gcann!' -GitArgs @('commit', '--verbose', '--all', '--date=now', '--no-edit', '--amend')
Register-GitAlias -Name 'gcn!' -GitArgs @('commit', '--verbose', '--no-edit', '--amend')
Register-GitAlias -Name 'gpf!' -GitArgs @('push', '--force')

# ─── Git Branch Tab Completion ───────────────────────────────────────────────

function _Get-GitBranches {
	param([string]$WordToComplete = '', [switch]$IncludeRemote)
	$branches = @(git branch --format='%(refname:short)' 2>$null)
	if ($IncludeRemote) {
		$branches += @(git branch -r --format='%(refname:short)' 2>$null)
	}
	$branches |
		Where-Object { $_ -like "$WordToComplete*" } |
		ForEach-Object {
			[System.Management.Automation.CompletionResult]::new(
				$_, $_, [System.Management.Automation.CompletionResultType]::ParameterValue, $_
			)
		}
}

# Commands created by Register-GitAlias or manually defined with $ExtraArgs parameter
$_extraArgsBranchCmds = @(
	'gco', 'gcb', 'gcB', 'gcor',             # checkout
	'gsw', 'gswc',                            # switch
	'gm', 'gms', 'gmff',                      # merge
	'grb', 'grbi', 'grbo',                    # rebase
	'gbd', 'gbD', 'gbm', 'gbnm',             # branch operations
	'gcp', 'gcpa', 'gcpc',                    # cherry-pick
	'grev',                                   # revert
	'ggpnp'                                   # pull+push wrapper
)

# Manually defined functions with $Args parameter
$_argsBranchCmds = @(
	'ggl', 'ggp', 'ggu', 'ggf', 'ggfl'      # push/pull wrappers
)

# Commands that benefit from remote branch completion (Register-GitAlias)
$_extraArgsRemoteCmds = @('gpod', 'gpu', 'gfo')

foreach ($cmd in $_extraArgsBranchCmds) {
	Register-ArgumentCompleter -CommandName $cmd -ParameterName 'ExtraArgs' -ScriptBlock {
		param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
		_Get-GitBranches -WordToComplete $wordToComplete
	}
}

foreach ($cmd in $_argsBranchCmds) {
	Register-ArgumentCompleter -CommandName $cmd -ParameterName 'Args' -ScriptBlock {
		param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
		_Get-GitBranches -WordToComplete $wordToComplete
	}
}

foreach ($cmd in $_extraArgsRemoteCmds) {
	Register-ArgumentCompleter -CommandName $cmd -ParameterName 'ExtraArgs' -ScriptBlock {
		param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
		_Get-GitBranches -WordToComplete $wordToComplete -IncludeRemote
	}
}

Remove-Variable _extraArgsBranchCmds, _argsBranchCmds, _extraArgsRemoteCmds

# Native git command branch completion
Register-ArgumentCompleter -Native -CommandName git -ScriptBlock {
	param($wordToComplete, $commandAst, $cursorPosition)
	$tokens = $commandAst.CommandElements
	if ($tokens.Count -lt 2) { return }
	$sub = $tokens[1].ToString()
	$branchSubs = @(
		'checkout', 'switch', 'merge', 'rebase', 'cherry-pick', 'revert',
		'branch', 'push', 'pull', 'reset', 'diff', 'log', 'show', 'worktree'
	)
	if ($sub -in $branchSubs -and -not $wordToComplete.StartsWith('-')) {
		_Get-GitBranches -WordToComplete $wordToComplete -IncludeRemote
	}
}
