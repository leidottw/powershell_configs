$PSScriptRoot_ = Split-Path -Parent $MyInvocation.MyCommand.Path

. "$PSScriptRoot_\git-aliases.ps1"
. "$PSScriptRoot_\prompt.ps1"
