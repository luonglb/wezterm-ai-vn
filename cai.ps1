# cai.ps1 - cai "doi AI trong WezTerm" (wezterm-ai-vn) bang 1 dong. Mo PowerShell (khong can Admin) roi dan:
#   irm https://raw.githubusercontent.com/luonglb/wezterm-ai-vn/main/cai.ps1 | iex
# Viec no lam: cai Git neu chua co (winget) -> hoi thu muc goc (vd D:\AI) -> tai bo cai ve <goc>\wezterm-ai
# (da co thi cap nhat) -> chay khoi-phuc.ps1 -CaiAI (cai WezTerm, Node, glow, Claude Code, Codex + cau hinh).
# File nao da co tren may deu duoc sao luu *.bak-<gio> truoc khi ghi de. Khong chua API key / mat khau.
# Bien moi truong tuy chon: WEZAI_GOC = thu muc goc (khoi hoi) / WEZAI_NGUON = nguon git khac (de thu).
# File nay chi dung chu ASCII: irm | iex khong phu thuoc bang ma.

& {
    $ErrorActionPreference = 'Stop'
    $nguon = if ($env:WEZAI_NGUON) { $env:WEZAI_NGUON } else { 'https://github.com/luonglb/wezterm-ai-vn' }
    function Lam-MoiPath { $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User') }

    Write-Host "`n== Cai doi AI trong WezTerm (ban dua tren hionvn/wezterm-ai cua Hion) ==" -ForegroundColor Cyan

    # 1) Git
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
            Write-Host 'May chua co Git va winget. Cai Git tai https://git-scm.com/download/win roi chay lai dong lenh.' -ForegroundColor Yellow
            return
        }
        Write-Host '[1/3] Cai Git (winget)...'
        winget install --id Git.Git -e --silent --accept-source-agreements --accept-package-agreements | Out-Null
        Lam-MoiPath
        if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
            Write-Host 'Cai Git chua xong. Dong PowerShell, mo lai roi chay lai dong lenh.' -ForegroundColor Yellow
            return
        }
    } else { Write-Host '[1/3] Git: da co' }

    # 2) Thu muc goc (giong goi y cua khoi-phuc.ps1: o con trong nhieu nhat)
    $goc = $env:WEZAI_GOC
    if (-not $goc -and (Test-Path "$HOME\.wez-ai.json")) { try { $goc = (Get-Content "$HOME\.wez-ai.json" -Raw | ConvertFrom-Json).aiRoot } catch {} }
    if (-not $goc) {
        $o = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Free } | Sort-Object Free -Descending | Select-Object -First 1
        $goiY = if ($o) { "$($o.Root.TrimEnd('\'))\AI" } else { "$HOME\AI" }
        $goc = Read-Host "[2/3] De cac du an AI o thu muc nao? (Enter = $goiY)"
        if (-not $goc) { $goc = $goiY }
    }
    $goc = $goc.TrimEnd('\')
    while (-not (Test-Path (Split-Path $goc -Qualifier))) { $goc = (Read-Host "May khong co o $(Split-Path $goc -Qualifier). Thu muc nao? (vd D:\AI)").TrimEnd('\') }
    New-Item -ItemType Directory -Force -Path $goc | Out-Null
    $repo = Join-Path $goc 'wezterm-ai'

    # 3) Tai / cap nhat bo cai
    if (Test-Path (Join-Path $repo '.git')) {
        Write-Host "[3/3] Da co $repo -> cap nhat (git pull)"
        git -C $repo pull --ff-only
        if ($LASTEXITCODE) { Write-Host "git pull loi (thu muc co file sua tay?). Xem: git -C $repo status" -ForegroundColor Yellow; return }
    } elseif (Test-Path $repo) {
        Write-Host "$repo da co nhung khong phai ban git. Doi ten hoac xoa thu muc do roi chay lai." -ForegroundColor Yellow
        return
    } else {
        Write-Host "[3/3] Tai bo cai ve $repo"
        git clone $nguon $repo
        if ($LASTEXITCODE) { Write-Host 'git clone loi (mang?). Chay lai dong lenh.' -ForegroundColor Yellow; return }
    }

    Write-Host "`nChay khoi-phuc.ps1 (cai WezTerm, Node, glow, Claude Code, Codex + cau hinh)..." -ForegroundColor Cyan
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $repo 'khoi-phuc.ps1') -CaiAI -AIRoot $goc
    Write-Host "`nXong. Doc tiep: $repo\HUONG-DAN-NGUOI-MOI.md (dang nhap claude, codex; mo WezTerm)." -ForegroundColor Green
}
