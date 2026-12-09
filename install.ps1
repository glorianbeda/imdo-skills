$ErrorActionPreference = "Stop"
$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { "" }

function Install-ImdoSkills {
    param(
        [switch]$Global,
        [string]$Project = (Get-Location).Path,
        [switch]$WithAgentsMd
    )

    $RepoUrl = "https://github.com/glorianbeda/imdo-skills.git"
    $Skills = @("discuss", "improvements", "list-tasks", "do", "release", "release-publish", "release-publish-mayor", "ui-ux-pro-max")

    Write-Host ""
    Write-Host "🚀 Antigravity Workflow Skills Installer (Windows)" -ForegroundColor Cyan
    Write-Host "=================================================" -ForegroundColor Cyan

    $TempDir = $null

    try {
        if ($ScriptDir -and (Test-Path (Join-Path $ScriptDir "skills"))) {
            $SourceRoot = $ScriptDir
        } else {
            if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
                Write-Host "❌ Git tidak ditemukan. Silakan install Git for Windows terlebih dahulu." -ForegroundColor Red
                return
            }
            Write-Host "📦 Mengunduh skills dari GitHub..." -ForegroundColor Yellow
            $TempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("ag-skills-" + [System.Guid]::NewGuid().ToString("N"))
            git clone --depth 1 --quiet $RepoUrl $TempDir
            $SourceRoot = $TempDir
        }

        if ($Global) {
            $DestBase = Join-Path $HOME ".agents\skills"
            Write-Host "📍 Mode: Global Installation ($DestBase)" -ForegroundColor Gray
        } else {
            $ResolvedProject = (Resolve-Path $Project).Path
            $DestBase = Join-Path $ResolvedProject ".agent\skills"
            Write-Host "📍 Mode: Project Installation ($DestBase)" -ForegroundColor Gray
        }

        if (-not (Test-Path $DestBase)) {
            New-Item -ItemType Directory -Path $DestBase -Force | Out-Null
        }

        foreach ($Skill in $Skills) {
            $Src = Join-Path $SourceRoot "skills\$Skill"
            $Dst = Join-Path $DestBase $Skill
            if (Test-Path $Dst) {
                Remove-Item -Path $Dst -Recurse -Force
                Write-Host "  ↻ Memperbarui skill: $Skill" -ForegroundColor Green
            } else {
                Write-Host "  ✓ Menginstall skill: $Skill" -ForegroundColor Green
            }
            Copy-Item -Path $Src -Destination $Dst -Recurse -Force
        }

        if ($WithAgentsMd -and -not $Global) {
            $AgentsDst = Join-Path $ResolvedProject "AGENTS.md"
            if (-not (Test-Path $AgentsDst)) {
                Copy-Item -Path (Join-Path $SourceRoot "templates\AGENTS.md") -Destination $AgentsDst
                Write-Host "  ✓ Membuat $AgentsDst" -ForegroundColor Green
            } else {
                Write-Host "  ⚠️  AGENTS.md sudah ada (dilewati)." -ForegroundColor Yellow
            }
        }

        Write-Host ""
        Write-Host "✅ Semua skills berhasil diinstall di: $DestBase" -ForegroundColor Green
        Write-Host ""
        Write-Host "💡 Cara pakai:" -ForegroundColor Cyan
        Write-Host "   /discuss <topik>      -> Analisis sistem & arsitektur"
        Write-Host "   /improvements <topik> -> Buat PRD & Dual-Track Tasks"
        Write-Host "   /list-tasks           -> Monitor progres task"
        Write-Host "   /do                     -> Eksekusi task paralel (Frontend + Backend)"
        Write-Host "   /release                -> Hapus docs/ & buat CHANGELOG.md sesuai tanggal"
        Write-Host "   /release-publish        -> Publish versi minor baru (v2.x -> v2.(x+1))"
        Write-Host "   /release-publish-mayor  -> Publish versi major/parent baru (v2.x -> v3.0)"
        Write-Host ""
    }
    finally {
        if ($TempDir -and (Test-Path $TempDir)) {
            Remove-Item -Path $TempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

Install-ImdoSkills @args
