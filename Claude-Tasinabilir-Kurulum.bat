<# : Pouch Monkey - tasinabilir Claude Code, tek dosyalik kurulum (batch + PowerShell)
@echo off
setlocal
title Pouch Monkey - Kurulum
set "KURULUM_DOSYA=%~f0"
set "KURULUM_HEDEF_ARG=%~1"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=[IO.File]::ReadAllText($env:KURULUM_DOSYA,[Text.Encoding]::UTF8); & ([ScriptBlock]::Create($s))"
set "KOD=%errorlevel%"
if not defined KURULUM_SESSIZ pause
exit /b %KOD%
#>

# =============================================================================
#  POUCH MONKEY - TAŞINABİLİR CLAUDE CODE KURULUMU   (Punch'ın anısına)
#
#  Claude Code'u bir USB belleğe / harici diske taşınabilir şekilde kurar.
#  Taktığın her Windows bilgisayarda kendi Claude hesabınla çalışır; program,
#  ayarlar ve giriş bilgisi sürücüde durur, bilgisayara kurulum yapılmaz.
#
#  - Claude Code resmi sunucudan (downloads.claude.ai) indirilir,
#    SHA256 ve dijital imza ile doğrulanır.
#  - PortableGit resmi GitHub sayfasından (git-for-windows) indirilir,
#    SHA256 ve dijital imza ile doğrulanır.
#  - İndirmeler hız için önce bilgisayarın geçici klasörüne yapılır, orada
#    doğrulanır, sonra sürücüye taşınır; geçici dosyalar kurulum sonunda silinir.
#  - Disk bölümlendirilmez/biçimlendirilmez; sürücüde ClaudeTasinabilir
#    klasörü açılır. Var olan kurulumda giriş bilgisi ve ayarlar korunur.
#
#  Kullanım : çift tıkla.
#  Gelişmiş : Claude-Tasinabilir-Kurulum.bat "E:\BaskaKlasor"
#
#  Resmi bir Anthropic ürünü değildir.
# =============================================================================

$ErrorActionPreference = 'Stop'
$ProgressPreference    = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}

$etkilesimli = -not $env:KURULUM_SESSIZ

# ----------------------------------------------------------------------------
#  Pouch Monkey ekranı (Punch'ın anısına)
#  Üstte sabit duran başlık ve köşede dönen 3D bir muz. Renkli çizim yalnızca
#  destekleyen pencerelerde açılır; eski konsolda, dar pencerede ya da çıktı
#  dosyaya yönlendirilmişse sade yazı kullanılır.
# ----------------------------------------------------------------------------
$E  = [char]27
$R0 = "$E[0m"
$VT = $false
try { $VT = [bool]$Host.UI.SupportsVirtualTerminal -and -not [Console]::IsOutputRedirected } catch {}
function Renk([int]$r, [int]$g, [int]$b) { "$E[38;2;$r;$g;${b}m" }

# Bazı terminallerde (ör. Windows Terminal) curl gibi bir program çalışınca renk kodlarının
# işlenmesi kapanabiliyor; o zaman kodlar ekrana "←[38;2..." diye düz yazı olarak düşer.
# Her renkli yazıdan önce bu ayar yeniden açılır.
$vtAyar = $false
if ($VT) {
    try {
        Add-Type -Namespace PouchMonkey -Name Konsol -MemberDefinition '[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int n); [DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr h, out uint m); [DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr h, uint m);'
        $vtAyar = $true
    } catch {}
}
function VtAc {
    if (-not $vtAyar) { return }
    try {
        $h = [PouchMonkey.Konsol]::GetStdHandle(-11); $m = [uint32]0
        if ([PouchMonkey.Konsol]::GetConsoleMode($h, [ref]$m) -and -not ($m -band 4)) { [void][PouchMonkey.Konsol]::SetConsoleMode($h, ($m -bor 4)) }
    } catch {}
}

# Dönen muz: 36 kare (her biri 10 derece), 13 satır x 28 sütun. Bir kez hesaplanıp
# buraya düz metin olarak kondu. Parlaklık sırası ".,-~:;=!*#$@" (koyudan açığa);
# uç ve sap aynı sırayla "abcdefghijkl" harfleriyle işaretli, kahverengi çizilir.
$MUZ = @'
                            
                            
                            
                            
                            
                            
                       kk   
    #$$###;       $@@@$#:   
    !!*##$$$$$$$$$$$#!=:-   
     !!!!!!!*!!!!===;::~    
      .;========;;:::-.     
          .-~----..         
                            
~
                            
                            
                            
                            
                            
                            
                      @@if  
     $$$#;       #@@@@#!:   
     *#$$$@@@@@@@$$#*!;;~   
     !!!****#***!==;;;;-    
      :=!!!========:~.      
         .,~~~--,..         
                            
~
                            
                            
                            
                            
                            
                       lif  
                    #@@#=   
      $#         @@@@*!=:   
     *$@@@@@@@@@$$#*==;;.   
     !!**####***!=;;;=~.    
      ;!!!!==!===;;:-.      
         .~:~~~-...         
                            
~
                            
                            
                            
                            
                       ll   
                      kjg   
                   @@$!!~   
                @@@$*==;,   
      #@@@@@@@@$$#!==;=-    
      =!#@@$@**!!===;:.     
       =!!===!===;:-..      
         ~:~~~~-...         
                            
~
                            
                            
                            
                            
                      kie   
                    @$ig    
                  @$#!!:    
               @@$#*===-    
       @@@@@@@@$#*===;-.    
       !@@$@@*!!===;~..     
       =!!!!==!=;;~..       
         ~::~~-,..          
                            
~
                            
                            
                            
                      k     
                     hhb    
                  $$*!;     
                $$#*==:     
              @$#*!!=;,     
        @@@@@$##!!==:-.     
        $@@$$$!!=;;~..      
        ;#=!!==;:~..        
         -:::~-,..          
                            
~
                            
                            
                            
                    ih      
                   khf      
                 $*!=-      
               $#*!!=,      
             $##*!!=~.      
          @@$$*!!==~..      
         $$$$!!=;:~..       
         ##!!=;:~,..        
          :::--...          
                            
~
                            
                            
                            
                  ih        
                iiie        
               #*!=~.       
              #*!!=~.       
             #*!==:-.       
           ##!!=;:-.        
          ##*!=::,..        
          #*=;:~,..         
           :~-,..           
                            
~
                            
                            
                            
                hg          
              hiif          
             **!=:-         
            **!!=:-         
            *!==;~,         
           *!=;;~-.         
           *=;::,,.         
           =;~~,..          
           ~--...           
                            
~
                            
                            
              h             
             ihc            
             !;;            
            *!;:-           
           !!!;:~.          
           !==:~-.          
           =;;~-,.          
           ;;:-,,.          
           ::~,...          
            -,...           
                            
~
                            
                            
                            
           ih               
           hffa             
          !=;:~.            
          !=;:~-.           
          ==::~-.           
          ;;:~~-..          
          ;:~--,..          
           ~~-,...          
            ,,....          
                            
~
                            
                            
                            
         hh                 
         igfa               
        =!=;:-              
        ===;:~,             
        ==;::~-,            
         ;;::~-,,-          
         ::~~--,,--         
          ~--,,,..,         
            ,.....          
                            
~
                            
                            
                            
       hh                   
       ihf                  
       !==;~                
       ==;;:~-              
       ==;;::~~~            
       :;;:::~~~~:#         
        ~~~~~~--~~~~        
         ------,,,-,        
           ........         
                            
~
                            
                            
                            
      g                     
     hii                    
      !!=;~                 
      !===;:~               
      ====;;:::             
      :;;;;::::::=**!       
       ~~::::~~::::;:       
         ----~---,,~.       
           .........        
                            
~
                            
                            
                            
                            
    iig                     
     ii=:                   
     !!!==;                 
     =!====;;;              
     :;==;;;;;;==!***=      
      -~:;;;::::;;;=;,      
        ,-~~~~~~----,.      
           ...,,,...        
                            
~
                            
                            
                            
                            
    he                      
    iid                     
    !**!!=                  
    =!!!!!!!!               
     =!=====!!!!!****!:     
      :;==;;;;;;!=!!:-.     
       ,-~::::::~~~~-,      
          ...,,,,,..        
                            
~
                            
                            
                            
                            
                            
   ijg                      
    ***!-                   
    !!******         @@     
    ;!==!!!*****#####*=-    
     ~=============;:~-,    
       ,:;;;;;:;::~~~~.     
          ..,,---,..        
                            
~
                            
                            
                            
                            
                            
                            
   jj**                     
    *#####*=       $@@@#    
    !!!**######$$$$##*=~    
     =!!====!!!!!==;;~~~    
       ~;;===;;;;;:::-.     
          ..,---,,..        
                            
~
                            
                            
                            
                            
                            
                            
    kj                      
    #$$###;       $@@@$#:   
    !!*##$$$$$$$$$$$#!=:-   
     !!!!!!!*!!!!===;::~    
      .;========;;:::-.     
          .-~----..         
                            
~
                            
                            
                            
                            
                            
                            
    kk                @@    
    j$$$#;       #@@@@#!:   
     *#$$$@@@@@@@$$#*!;;~   
     !!!****#***!==;;;;-    
      :=!!!========:~.      
         .,~~~--,..         
                            
~
                            
                            
                            
                            
                            
                            
                    #@@#=   
     i$#         @@@@*!=:   
     *$@@@@@@@@@$$#*==;;.   
     !!**####***!=;;;=~.    
      ;!!!!==!===;;:-.      
         .~:~~~-...         
                            
~
                            
                            
                            
                            
                            
                            
                   @@$!!~   
      ll        @@@$*==;,   
      #@@@@@@@@$$#!==;=-    
      =!#@@$@**!!===;:.     
       =!!===!===;:-..      
         ~:~~~~-...         
                            
~
                            
                            
                            
                            
                            
                    @$ig    
                  @$#!!:    
       lk      @@$#*===-    
       @@@@@@@@$#*===;-.    
       !@@$@@*!!===;~..     
       =!!!!==!=;;~..       
         ~::~~-,..          
                            
~
                            
                            
                            
                            
                            
                  $$*!;     
                $$#*==:     
              @$#*!!=;,     
        @@@@@$##!!==:-.     
        $@@$$$!!=;;~..      
        ;#=!!==;:~..        
         -:::~-,..          
                            
~
                            
                            
                            
                            
                   ki       
                 $*!=-      
               $#*!!=,      
             $##*!!=~.      
          @@$$*!!==~..      
         $$$$!!=;:~..       
         ##!!=;:~,..        
          :::--...          
                            
~
                            
                            
                            
                            
                iiie        
               #*!=~.       
              #*!!=~.       
             #*!==:-.       
           ##!!=;:-.        
          ##*!=::,..        
          #*=;:~,..         
           :~-,..           
                            
~
                            
                            
                            
                            
              hiif          
             **!=:-         
            **!!=:-         
            *!==;~,         
           *!=;;~-.         
           *=;::,,.         
           =;~~,..          
           ~--...           
                            
~
                            
                            
                            
                            
             !!;            
            *!=:-           
           !!!=:~.          
           !==;~-.          
           =;;:-,.          
           ;;:~,,.          
           ::~-...          
            -,...           
                            
~
                            
                            
                            
                            
           hffa             
          !=;:~.            
          !=;:~-.           
          ==::~-.           
          ;;:~~-..          
          ;:~--,..          
           ~~-,...          
            ,,....          
                            
~
                            
                            
                            
                            
         igfa               
        =!=;:-              
        ===;:~,             
        ==;::~-,            
         ;;::~-,,-          
         ::~~--,,--         
          ~--,,,..,         
            ,.....          
                            
~
                            
                            
                            
                            
        hf                  
       !==;~                
       ==;;:~-              
       ==;;::~~~            
       :;;:::~~~~:#         
        ~~~~~~--~~~~        
         ------,,,-,        
           ........         
                            
~
                            
                            
                            
                            
                            
      !!=;~                 
      !===;:~               
      ====;;:::             
      :;;;;::::::=**!       
       ~~::::~~::::;:       
         ----~---,,~.       
           .........        
                            
~
                            
                            
                            
                            
                            
     ii=:                   
     !!!==;                 
     =!====;;;      lk      
     :;==;;;;;;==!***=      
      -~:;;;::::;;;=;,      
        ,-~~~~~~----,.      
           ...,,,...        
                            
~
                            
                            
                            
                            
                            
                            
    !**!!=                  
    =!!!!!!!!        ki     
     =!=====!!!!!****!:     
      :;==;;;;;;!=!!:-.     
       ,-~::::::~~~~-,      
          ...,,,,,..        
                            
~
                            
                            
                            
                            
                            
                            
    ***!-                   
    !!******         @@c    
    ;!==!!!*****#####*=-    
     ~=============;:~-,    
       ,:;;;;;:;::~~~~.     
          ..,,---,..        
                            
~
                            
                            
                            
                            
                            
                            
     **                ki   
    *#####*=       $@@@#d   
    !!!**######$$$$##*=~    
     =!!====!!!!!==;;~~~    
       ~;;===;;;;;:::-.     
          ..,---,,..        
                            
'@
$POUCH = @'
██████╗  ██████╗ ██╗   ██╗ ██████╗██╗  ██╗
██╔══██╗██╔═══██╗██║   ██║██╔════╝██║  ██║
██████╔╝██║   ██║██║   ██║██║     ███████║
██╔═══╝ ██║   ██║██║   ██║██║     ██╔══██║
██║     ╚██████╔╝╚██████╔╝╚██████╗██║  ██║
╚═╝      ╚═════╝  ╚═════╝  ╚═════╝╚═╝  ╚═╝

███╗   ███╗ ██████╗ ███╗   ██╗██╗  ██╗███████╗██╗   ██╗
████╗ ████║██╔═══██╗████╗  ██║██║ ██╔╝██╔════╝╚██╗ ██╔╝
██╔████╔██║██║   ██║██╔██╗ ██║█████╔╝ █████╗   ╚████╔╝
██║╚██╔╝██║██║   ██║██║╚██╗██║██╔═██╗ ██╔══╝    ╚██╔╝
██║ ╚═╝ ██║╚██████╔╝██║ ╚████║██║  ██╗███████╗   ██║
╚═╝     ╚═╝ ╚═════╝ ╚═╝  ╚═══╝╚═╝  ╚═╝╚══════╝   ╚═╝
'@
$ALTYAZI1 = '♥ Punch''ın anısına'
$ALTYAZI2 = '  ·  taşınabilir Claude Code'
$MUZ_SUTUN = 2
$MUZ_GEN = 28
$YAZI_SUTUN = $MUZ_SUTUN + $MUZ_GEN + 3

# Mesajlar: [+] tamam, [*] bilgi, [!] uyarı, [x] hata
$MESAJ_RENK = @{ '+' = @(80, 250, 123, 'Green'); '*' = @(90, 200, 255, 'Cyan'); '!' = @(255, 200, 60, 'Yellow'); 'x' = @(255, 85, 85, 'Red') }
function Mesaj([string]$t, [string]$m) {
    $r = $MESAJ_RENK[$t]
    VtAc
    if ($VT) { Write-Host (' ' + (Renk $r[0] $r[1] $r[2]) + "[$t]" + $R0 + ' ' + $m) }
    else { Write-Host " [$t] " -ForegroundColor $r[3] -NoNewline; Write-Host $m }
}
function Baslik([string]$m) {
    Write-Host ''
    $cizgi = '═' * [math]::Max(3, 40 - $m.Length)
    VtAc
    if ($VT) { $c = Renk 90 200 255; Write-Host (" $c══[ $R0$m$c ]$cizgi$R0") }
    else { Write-Host " ══[ $m ]$cizgi" -ForegroundColor Cyan }
}

# Büyük yazı: dolu bloklar parlak (yeşilden maviye geçiş), çerçeve çizgileri gölge rengi
function Gecis([double]$t) { Renk 0 ([int](255 - 70 * $t)) ([int](150 + 105 * $t)) }
function YaziBoya([string]$s, [string]$ana) {
    $golge = Renk 38 96 88
    $sb = New-Object Text.StringBuilder
    $son = ''
    foreach ($ch in $s.ToCharArray()) {
        if ('█▀▄'.IndexOf($ch) -ge 0) { $k = $ana } elseif ($ch -eq ' ') { $k = $son } else { $k = $golge }
        if ($k -ne $son) { [void]$sb.Append($k); $son = $k }
        [void]$sb.Append($ch)
    }
    $sb.ToString() + $R0
}

# Her kare bir kez hazırlanır: imleci sakla, üst köşeye renkli çiz, imleci geri getir.
# Kare tek parça yazıldığı için alttaki yazılarla karışmaz.
function MuzKareleri {
    $ramp = '.,-~:;=!*#$@'; $uc = 'abcdefghijkl'
    $sari = @(); $kahve = @()
    for ($i = 0; $i -lt 12; $i++) {
        $t = $i / 11
        $sari += Renk ([int](120 + 135 * $t)) ([int](90 + 150 * $t)) ([int](120 * $t))
        $kahve += Renk ([int](85 + 90 * $t)) ([int](55 + 70 * $t)) ([int](25 + 45 * $t))
    }
    $liste = New-Object System.Collections.Generic.List[byte[]]
    foreach ($kare in (($MUZ -replace "`r", '') -split "`n~`n")) {
        $sb = New-Object Text.StringBuilder
        [void]$sb.Append("$($E)7$E[?25l")
        $satirlar = $kare -split "`n"
        for ($y = 0; $y -lt $satirlar.Count; $y++) {
            [void]$sb.Append("$E[$($y + 1);$($MUZ_SUTUN)H")
            $son = ''
            foreach ($ch in $satirlar[$y].PadRight($MUZ_GEN).ToCharArray()) {
                if ($ch -eq ' ') { [void]$sb.Append(' '); continue }
                $i = $ramp.IndexOf($ch)
                if ($i -ge 0) { $k = $sari[$i] } else { $i = [math]::Max(0, $uc.IndexOf($ch)); $k = $kahve[$i]; $ch = $ramp[$i] }
                if ($k -ne $son) { [void]$sb.Append($k); $son = $k }
                [void]$sb.Append($ch)
            }
        }
        [void]$sb.Append("$R0$($E)8$E[?25h")
        $liste.Add([Text.Encoding]::ASCII.GetBytes($sb.ToString()))
    }
    $liste.ToArray()
}

# Muz açılışta bir tur döner (yaklaşık 2 saniye), sonra yandan görünüşte durur.
function MuzDondur {
    $kareler = MuzKareleri
    $out = [Console]::OpenStandardOutput()
    foreach ($i in (@(0..($kareler.Count - 1)) + 0)) {
        $b = $kareler[$i]
        $out.Write($b, 0, $b.Length); $out.Flush()
        Start-Sleep -Milliseconds 55
    }
}

# Başlığı çizer; pencere uygunsa onu en üstte sabitler ve muzu bir tur döndürür.
function EkranAc {
    VtAc
    if ($VT -and $etkilesimli) {
        if ([Console]::WindowWidth -lt 100 -or [Console]::WindowHeight -lt 34) {
            try { [Console]::SetWindowSize([math]::Min(120, [Console]::LargestWindowWidth), [math]::Min(38, [Console]::LargestWindowHeight)) } catch {}
        }
        $yazi = $POUCH -split "`r?`n"
        if ([Console]::WindowWidth -ge ($YAZI_SUTUN + 58) -and [Console]::WindowHeight -ge ($yazi.Count + 12)) {
            Write-Host "$E[2J$E[3J$E[H" -NoNewline
            for ($i = 0; $i -lt $yazi.Count; $i++) {
                $t = ''
                if ($yazi[$i].Trim()) { $t = YaziBoya $yazi[$i] (Gecis ($i / ($yazi.Count - 1))) }
                Write-Host ((' ' * ($YAZI_SUTUN - 1)) + $t)
            }
            Write-Host ((' ' * ($YAZI_SUTUN - 1)) + (Renk 242 140 160) + $ALTYAZI1 + (Renk 120 120 120) + $ALTYAZI2 + $R0)
            Write-Host ((Renk 60 60 60) + ('─' * ([Console]::WindowWidth - 1)) + $R0)
            Write-Host ("$E[{0};{1}r$E[{0};1H" -f ($yazi.Count + 3), [Console]::WindowHeight) -NoNewline
            $script:sabitBaslik = $true
            MuzDondur
            return
        }
    }
    if ($etkilesimli) { Clear-Host }
    Write-Host ''
    Write-Host '  POUCH MONKEY  -  taşınabilir Claude Code kurulumu' -ForegroundColor Green
    Write-Host '  Punch''ın anısına' -ForegroundColor Magenta
}
# Sabit alanı kaldırır; ekrandaki yazılar yerinde kalır.
# Önce altta iki boş satır açılır: sonra gelen "bir tuşa basın" satırı tüm ekranı
# kaydırıp logonun üst satırını silmesin.
$sabitBaslik = $false
function EkranKapat {
    if ($script:sabitBaslik) {
        VtAc
        Write-Host ''; Write-Host ''
        Write-Host "$E[2A$($E)7$E[r$($E)8$R0$E[?25h" -NoNewline
        $script:sabitBaslik = $false
    }
}

# İndirmeler önce bilgisayarın kendi geçici klasörüne (hızlı disk) yapılır, orada doğrulanır,
# sonra sürücüye tek seferde taşınır. Windows USB belleklerde yazma önbelleğini kapattığı için
# doğrudan belleğe parça parça indirmek çok yavaş olabiliyor. Geçici klasör sonda silinir.
$YEREL_TEMP = [IO.Path]::GetTempPath()
$CURL = Join-Path $env:SystemRoot 'System32\curl.exe'
function Indir([string]$url, [string]$dosya) {
    if ((Test-Path $CURL) -and -not $env:KURULUM_CURLSUZ) {
        $eap = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        & $CURL -L --fail --retry 3 --retry-delay 2 --progress-bar -o $dosya $url
        $ok = ($LASTEXITCODE -eq 0) -and (Test-Path $dosya)
        $ErrorActionPreference = $eap
        if ($ok) { return }
        Mesaj '!' 'curl ile indirilemedi, başka yöntemle deneniyor...'
        Remove-Item $dosya -Force -ErrorAction SilentlyContinue
    }
    (New-Object Net.WebClient).DownloadFile($url, $dosya)
}

function SureYaz([double]$sn) {
    if ($sn -lt 60) { return ('{0} sn' -f [int][math]::Ceiling($sn)) }
    return ('{0} dk {1} sn' -f [int][math]::Floor($sn / 60), ([int][math]::Floor($sn) % 60))
}
function IlerlemeCiz([long]$bitti, [long]$toplam, [datetime]$bas, [int]$tamam, [int]$sayi) {
    if ($toplam -gt 0) { $oran = [math]::Min(1.0, $bitti / $toplam) } else { $oran = 1.0 }
    # Çok sayıda küçük dosyada süreyi dosya sayısı belirler; ikisinin ortalaması daha doğru tahmin verir.
    if ($sayi -gt 1) { $oran = ($oran + $tamam / $sayi) / 2 }
    $dolu = [int][math]::Floor($oran * 30)
    $s = ' {0,3}%  {1}/{2} MB' -f [int][math]::Floor($oran * 100), [int][math]::Round($bitti / 1MB), [int][math]::Round($toplam / 1MB)
    if ($sayi -gt 1) { $s += "  $tamam/$sayi dosya" }
    $sn = ((Get-Date) - $bas).TotalSeconds
    if ($sn -gt 1) { $s += ('  {0:0.0} MB/sn' -f ($bitti / 1MB / $sn)) }
    if ($sn -gt 3 -and $oran -gt 0.01 -and $oran -lt 1) { $s += '  kalan ~' + (SureYaz ($sn * (1 - $oran) / $oran)) }
    if ($VT) { $cubuk = '  ' + (Renk 80 250 123) + ('█' * $dolu) + (Renk 60 60 60) + ('░' * (30 - $dolu)) + $R0; $cubukGen = 32 }
    else { $cubuk = '  [' + ('#' * $dolu) + ('-' * (30 - $dolu)) + ']'; $cubukGen = 34 }
    $w = 0; try { $w = [Console]::WindowWidth - 1 } catch {}
    VtAc
    if ($w -gt 40 -and ($cubukGen + $s.Length) -gt $w) { $s = $s.Substring(0, $w - $cubukGen) }
    Write-Host ("`r" + $cubuk + $s + (' ' * [math]::Max(0, $w - $cubukGen - $s.Length))) -NoNewline
}
# Bir dosyayı ya da klasörün tamamını ilerleme çubuğu göstererek kopyalar.
function Kopyala([string]$kaynak, [string]$hedef) {
    $isler = New-Object System.Collections.Generic.List[object]
    $toplam = 0L
    if (Test-Path -LiteralPath $kaynak -PathType Leaf) {
        $l = (Get-Item -LiteralPath $kaynak).Length
        $isler.Add(@($kaynak, $hedef, $l)); $toplam = $l
    } else {
        $kok = [IO.Path]::GetFullPath($kaynak).TrimEnd('\')
        [void][IO.Directory]::CreateDirectory($hedef)
        foreach ($k in [IO.Directory]::EnumerateDirectories($kok, '*', 'AllDirectories')) {
            [void][IO.Directory]::CreateDirectory($hedef + $k.Substring($kok.Length))
        }
        foreach ($f in [IO.Directory]::EnumerateFiles($kok, '*', 'AllDirectories')) {
            $l = (New-Object IO.FileInfo $f).Length
            $isler.Add(@($f, ($hedef + $f.Substring($kok.Length)), $l)); $toplam += $l
        }
    }
    $tampon = New-Object byte[] (4MB)
    $bitti = 0L; $tamam = 0; $bas = Get-Date; $son = [datetime]::MinValue
    IlerlemeCiz 0 $toplam $bas 0 $isler.Count
    foreach ($is in $isler) {
        $g = New-Object IO.FileStream($is[0], [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read, 65536)
        try {
            $c = New-Object IO.FileStream($is[1], [IO.FileMode]::Create, [IO.FileAccess]::Write, [IO.FileShare]::None, 65536)
            try {
                while (($n = $g.Read($tampon, 0, $tampon.Length)) -gt 0) {
                    $c.Write($tampon, 0, $n)
                    $bitti += $n
                    if (((Get-Date) - $son).TotalMilliseconds -ge 250) { IlerlemeCiz $bitti $toplam $bas $tamam $isler.Count; $son = Get-Date }
                }
            } finally { $c.Dispose() }
        } finally { $g.Dispose() }
        [IO.File]::SetLastWriteTimeUtc($is[1], [IO.File]::GetLastWriteTimeUtc($is[0]))
        $tamam++
        if (((Get-Date) - $son).TotalMilliseconds -ge 250) { IlerlemeCiz $bitti $toplam $bas $tamam $isler.Count; $son = Get-Date }
    }
    IlerlemeCiz $toplam $toplam $bas $isler.Count $isler.Count
    Write-Host ''
}
# Aynı diskteyse anında taşır; başka diske ilerleme çubuğuyla kopyalar, sonra kaynağı siler.
function Tasi([string]$kaynak, [string]$hedef) {
    if ([IO.Path]::GetPathRoot([IO.Path]::GetFullPath($kaynak)) -eq [IO.Path]::GetPathRoot([IO.Path]::GetFullPath($hedef))) {
        Move-Item -LiteralPath $kaynak -Destination $hedef
        return
    }
    Kopyala $kaynak $hedef
    Remove-Item -LiteralPath $kaynak -Recurse -Force -ErrorAction SilentlyContinue
}

function Yaz([string]$m, [string]$renk = 'Gray') { Write-Host $m -ForegroundColor $renk }
function Sor([string]$soru) {
    if (-not $etkilesimli) { return $true }
    while ($true) {
        $c = (Read-Host "$soru (E/H)").Trim().ToUpperInvariant()
        if ($c -eq 'E') { return $true }
        if ($c -eq 'H') { return $false }
    }
}
function DosyaYaz([string]$yol, [string]$icerik, [switch]$Bom) {
    $icerik = $icerik -replace "`r?`n", "`r`n"
    if ($Bom) { $enc = New-Object Text.UTF8Encoding $true } else { $enc = New-Object Text.ASCIIEncoding }
    [IO.File]::WriteAllText($yol, $icerik, $enc)
}

# ----------------------------------------------------------------------------
#  Sürücüye yazılacak dosyalar
# ----------------------------------------------------------------------------

$ORTAM_BAT = @'
@echo off
rem Tasinabilir Claude Code ortami: her seyi bu surucuye yonlendirir, bilgisayara yazmaz.
rem Baslat.bat ve Guncelle.bat bunu cagirir; tek basina calistirmaya gerek yok.

for %%I in ("%~dp0..") do set "R=%%~fI"
if "%R:~-1%"=="\" set "R=%R:~0,-1%"
if not exist "%R%\bin\claude.exe" (
  echo Claude programi bulunamadi: "%R%\bin\claude.exe"
  exit /b 1
)

set "HOME=%R%\home"
set "USERPROFILE=%R%\home"
set "APPDATA=%R%\home\AppData\Roaming"
set "LOCALAPPDATA=%R%\home\AppData\Local"
if not defined TASINABILIR_YEREL_TEMP set "TASINABILIR_YEREL_TEMP=%TEMP%"
set "TEMP=%R%\temp"
set "TMP=%R%\temp"
set "CLAUDE_CONFIG_DIR=%R%\home\.claude"
set "CLAUDE_CODE_GIT_BASH_PATH=%R%\git\bin\bash.exe"
set "DISABLE_AUTOUPDATER=1"
set "PATH=%R%\bin;%R%\git\cmd;%PATH%"

rem Bilgisayarda tanimli API anahtari / baska saglayici ayari varsa yok say:
rem Claude her zaman senin hesabinla (abonelikle) calissin.
set "ANTHROPIC_API_KEY="
set "ANTHROPIC_AUTH_TOKEN="
set "ANTHROPIC_BASE_URL="
set "ANTHROPIC_MODEL="
set "CLAUDE_CODE_OAUTH_TOKEN="
set "CLAUDE_CODE_USE_BEDROCK="
set "CLAUDE_CODE_USE_VERTEX="
set "CLAUDE_CODE_USE_FOUNDRY="

for %%D in ("%HOME%" "%APPDATA%" "%LOCALAPPDATA%" "%TEMP%" "%CLAUDE_CONFIG_DIR%" "%R%\calisma") do if not exist "%%~D\" mkdir "%%~D"
exit /b 0
'@

$BASLAT_BAT = @'
@echo off
setlocal EnableExtensions
title Pouch Monkey - Claude Code
if not exist "%~dp0bin\claude.exe" (
  echo Claude programi bulunamadi: "%~dp0bin\claude.exe"
  goto :hata
)

rem Calisma klasoru: ustune surukle-birak > secim penceresi > buradaki "calisma"
rem Secim penceresi ve logo, ortam ayarlarindan ONCE acilir. Ortam kullanici klasorunu
rem (USERPROFILE) bu surucuye yonlendiriyor; bircok bilgisayarda Masaustu gibi klasorler
rem buna gore surucude aranip bulunamadigi icin pencere bozuluyordu.
set "WORK="
if not "%~1"=="" if exist "%~1\" set "WORK=%~f1"
if defined WORK goto :logo

chcp 65001 >nul
for /f "usebackq delims=" %%F in (`powershell -NoProfile -STA -Command "[Console]::OutputEncoding=(New-Object Text.UTF8Encoding $false); Add-Type -AssemblyName System.Windows.Forms; $d=New-Object System.Windows.Forms.FolderBrowserDialog; $d.Description='Claude hangi klasorde calissin?   (Iptal = surucudeki calisma klasoru)'; $o=New-Object System.Windows.Forms.Form -Property @{TopMost=$true;Opacity=0;ShowInTaskbar=$false;Width=1;Height=1;StartPosition='Manual';Location=(New-Object System.Drawing.Point -32000,-32000)}; $o.Show(); $o.Activate(); try { if($d.ShowDialog($o) -eq 'OK'){$d.SelectedPath} } finally { $o.Close() }"`) do set "WORK=%%F"

:logo
cls
if exist "%~dp0araclar\logo.ps1" powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0araclar\logo.ps1"

call "%~dp0araclar\ortam.bat" || goto :hata
if not defined WORK set "WORK=%R%\calisma"
cd /d "%WORK%" || (echo Klasore girilemedi: "%WORK%" & pause & exit /b 1)
echo.
echo   Claude Code (tasinabilir) - hesap ve ayarlar bu surucude.
echo   Calisma klasoru: %CD%
echo   Cikmak icin /exit yaz. Surucuyu Claude kapandiktan sonra "Guvenle kaldir" ile cikar.
echo.
"%R%\bin\claude.exe"

rem Gecici dosyalari temizle
cd /d "%R%\"
if defined R if exist "%R%\temp\" rmdir /s /q "%R%\temp"
endlocal
exit /b 0

:hata
echo.
echo Ortam hazirlanamadi.
pause
exit /b 1
'@

$GUNCELLE_BAT = @'
@echo off
setlocal EnableExtensions
title Pouch Monkey - guncelleme
cls
if exist "%~dp0araclar\logo.ps1" powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0araclar\logo.ps1"
call "%~dp0araclar\ortam.bat" || goto :son
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%R%\araclar\guncelle.ps1"
:son
echo.
pause
endlocal
'@

$GUNCELLE_PS1 = @'
# Tasinabilir Claude Code guncelleyici (Guncelle.bat cagirir).
# Resmi kaynaktan en yeni surumu indirir, SHA256 ile dogrular, bin\claude.exe'yi degistirir.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}

$R    = Split-Path -Parent $PSScriptRoot
$bin  = Join-Path $R 'bin\claude.exe'
$old  = Join-Path $R 'bin\claude-eski.exe'
$base = 'https://downloads.claude.ai/claude-code-releases'
$plat = 'win32-x64'   # x64 surumu ARM Windows'ta da calisir; surucu her bilgisayarda acilsin
$curl = Join-Path $env:SystemRoot 'System32\curl.exe'
# Once bilgisayarin hizli diskine indir, dogrula, sonra surucuye tasi (USB bellekte cok daha hizli).
$yerel = $env:TASINABILIR_YEREL_TEMP
if (-not $yerel -or -not (Test-Path $yerel)) { $yerel = Join-Path $R 'temp' }
$tmp  = Join-Path $yerel ('claude-yeni-' + [guid]::NewGuid().ToString('N') + '.exe')
$yeni = "$bin.yeni"

# Dosyayi ilerleme cubugu gostererek kopyalar.
function Kopyala([string]$k, [string]$h) {
    $g = [IO.File]::OpenRead($k)
    try {
        $c = [IO.File]::Create($h)
        try {
            $buf = New-Object byte[] (4MB)
            $top = $g.Length; $bit = 0L; $bas = Get-Date; $son = [datetime]::MinValue
            while (($n = $g.Read($buf, 0, $buf.Length)) -gt 0) {
                $c.Write($buf, 0, $n); $bit += $n
                if (((Get-Date) - $son).TotalMilliseconds -ge 250 -or $bit -eq $top) {
                    $son = Get-Date; $o = $bit / $top; $d = [int][math]::Floor($o * 30)
                    $s = '  [' + ('#' * $d) + ('-' * (30 - $d)) + ']' + (' {0,3}%  {1}/{2} MB' -f [int][math]::Floor($o * 100), [int][math]::Round($bit / 1MB), [int][math]::Round($top / 1MB))
                    $sn = ((Get-Date) - $bas).TotalSeconds
                    if ($sn -gt 1) { $s += ('  {0:0.0} MB/sn' -f ($bit / 1MB / $sn)) }
                    if ($sn -gt 3 -and $o -gt 0.01 -and $o -lt 1) { $s += ('  kalan ~{0} sn' -f [int][math]::Ceiling($sn * (1 - $o) / $o)) }
                    Write-Host ("`r" + $s + '          ') -NoNewline
                }
            }
        } finally { $c.Dispose() }
    } finally { $g.Dispose() }
    Write-Host ''
}

try {
    $cur = ((& $bin --version) -split ' ')[0]
    $ver = (Invoke-RestMethod "$base/latest").ToString().Trim()
    if ($ver -notmatch '^\d+\.\d+\.\d+') { throw 'En yeni surum bilgisi alinamadi.' }
    Write-Host "Kurulu surum : $cur"
    Write-Host "En yeni surum: $ver"
    if ($cur -eq $ver) { Write-Host 'Zaten guncel.'; return }

    $sum = (Invoke-RestMethod "$base/$ver/manifest.json").platforms.$plat.checksum
    if (-not $sum) { throw 'Dogrulama bilgisi alinamadi.' }

    New-Item -ItemType Directory -Force (Split-Path $tmp) | Out-Null
    Write-Host 'Indiriliyor (yaklasik 300 MB)...'
    $ok = $false
    if (Test-Path $curl) {
        $eap = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        & $curl -L --fail --retry 3 --retry-delay 2 --progress-bar -o $tmp "$base/$ver/$plat/claude.exe"
        $ok = ($LASTEXITCODE -eq 0) -and (Test-Path $tmp)
        $ErrorActionPreference = $eap
    }
    if (-not $ok) { (New-Object Net.WebClient).DownloadFile("$base/$ver/$plat/claude.exe", $tmp) }
    if ((Get-FileHash $tmp -Algorithm SHA256).Hash.ToLowerInvariant() -ne $sum) {
        throw 'Indirilen dosya dogrulanamadi; hicbir sey degistirilmedi.'
    }

    Write-Host 'Surucuye kopyalaniyor...'
    if ([IO.Path]::GetPathRoot($tmp) -eq [IO.Path]::GetPathRoot($bin)) { Move-Item $tmp $yeni -Force } else { Kopyala $tmp $yeni }
    if (Test-Path $old) { Remove-Item $old -Force }
    Move-Item $bin $old
    Move-Item $yeni $bin
    Write-Host "Guncellendi: $cur -> $ver   (eski surum bin\claude-eski.exe olarak duruyor)"
}
catch {
    Write-Host "HATA: $($_.Exception.Message)"
    Write-Host 'Claude aciksa once kapatip tekrar dene.'
}
finally {
    if (Test-Path $tmp) { Remove-Item $tmp -Force -ErrorAction SilentlyContinue }
    if (Test-Path $yeni) { Remove-Item $yeni -Force -ErrorAction SilentlyContinue }
}
'@

$LOGO_PS1 = @'
# Pouch Monkey acilis logosu - Punch'in anisina.
# Baslat.bat ve Guncelle.bat cagirir: muz bir tur doner, sonra pencere normal devam eder.
# Renkli cizimi desteklemeyen ya da dar pencerede sade yazi basar.
try {
    $E = [char]27; $R0 = "$E[0m"
    $vt = $Host.UI.SupportsVirtualTerminal -and -not [Console]::IsOutputRedirected
    $yazi = @([IO.File]::ReadAllText((Join-Path $PSScriptRoot 'pouch.txt'), [Text.Encoding]::UTF8) -split "`r?`n")
    if (-not $vt -or [Console]::WindowWidth -lt 92 -or $yazi.Count -lt 15) {
        Write-Host ''
        Write-Host '  POUCH MONKEY  -  tasinabilir Claude Code' -ForegroundColor Green
        return
    }
    function Renk([int]$r, [int]$g, [int]$b) { "$E[38;2;$r;$g;${b}m" }
    $blok = [string][char]0x2588 + [char]0x2580 + [char]0x2584
    $golge = Renk 38 96 88
    Write-Host "$E[2J$E[3J$E[H" -NoNewline
    for ($i = 0; $i -lt 13; $i++) {
        $ana = Renk 0 ([int](255 - 70 * $i / 12)) ([int](150 + 105 * $i / 12))
        $sb = New-Object Text.StringBuilder
        [void]$sb.Append(' ' * 32)
        $son = ''
        foreach ($ch in $yazi[$i].ToCharArray()) {
            if ($blok.IndexOf($ch) -ge 0) { $k = $ana } elseif ($ch -eq ' ') { $k = $son } else { $k = $golge }
            if ($k -ne $son) { [void]$sb.Append($k); $son = $k }
            [void]$sb.Append($ch)
        }
        Write-Host ($sb.ToString() + $R0)
    }
    Write-Host ((' ' * 32) + (Renk 242 140 160) + $yazi[13] + (Renk 120 120 120) + $yazi[14] + $R0)
    Write-Host ((Renk 60 60 60) + ([string][char]0x2500 * ([Console]::WindowWidth - 1)) + $R0)

    $ramp = '.,-~:;=!*#$@'; $uc = 'abcdefghijkl'
    $sari = @(); $kahve = @()
    for ($i = 0; $i -lt 12; $i++) {
        $t = $i / 11
        $sari += Renk ([int](120 + 135 * $t)) ([int](90 + 150 * $t)) ([int](120 * $t))
        $kahve += Renk ([int](85 + 90 * $t)) ([int](55 + 70 * $t)) ([int](25 + 45 * $t))
    }
    $kareler = @(([IO.File]::ReadAllText((Join-Path $PSScriptRoot 'muz.txt')) -replace "`r", '') -split "`n~`n")
    foreach ($n in (@(0..($kareler.Count - 1)) + 0)) {
        $sb = New-Object Text.StringBuilder
        [void]$sb.Append("$($E)7$E[?25l")
        $satirlar = $kareler[$n] -split "`n"
        for ($y = 0; $y -lt $satirlar.Count; $y++) {
            [void]$sb.Append("$E[$($y + 1);2H")
            $son = ''
            foreach ($ch in $satirlar[$y].PadRight(28).ToCharArray()) {
                if ($ch -eq ' ') { [void]$sb.Append(' '); continue }
                $i = $ramp.IndexOf($ch)
                if ($i -ge 0) { $k = $sari[$i] } else { $i = [math]::Max(0, $uc.IndexOf($ch)); $k = $kahve[$i]; $ch = $ramp[$i] }
                if ($k -ne $son) { [void]$sb.Append($k); $son = $k }
                [void]$sb.Append($ch)
            }
        }
        [void]$sb.Append("$R0$($E)8$E[?25h")
        Write-Host $sb.ToString() -NoNewline
        Start-Sleep -Milliseconds 55
    }
}
catch { Write-Host "$R0" -NoNewline }
'@

$BENIOKU_TXT = @'
TAŞINABİLİR CLAUDE CODE
=======================
Bu klasördeki Claude Code, taktığın her Windows bilgisayarda kendi Claude
hesabınla çalışır. Program, ayarlar ve giriş bilgisi bu sürücüde durur;
bilgisayara kurulum yapılmaz. (Resmi bir Anthropic ürünü değildir.)

KULLANIM
1. Sürücüyü tak. (BitLocker açıksa şifre sorar.)
2. Baslat.bat dosyasına çift tıkla.
3. Açılan pencereden Claude'un çalışacağı klasörü seç.
   - İptal dersen buradaki "calisma" klasöründe açılır.
   - Bir klasörü Baslat.bat'ın üstüne sürükleyip bırakırsan doğrudan orada açılır.
4. İşin bitince /exit yaz.
5. "Donanımı güvenle kaldır" ile sürücüyü çıkar.

İLK KULLANIM (bir kez)
- (Önerilir) Önce sürücüyü BitLocker ile şifrele, sonra giriş yap; böylece
  giriş bilgin hiçbir zaman şifresiz yazılmamış olur.
  Dosya Gezgini > sürücüye sağ tık > "BitLocker'ı aç" > "Parola kullan".
  Kurtarma anahtarını bu sürücüye değil, başka bir yere kaydet.
  (BitLocker'ı açmak için Windows Pro gerekir; şifreli sürücü Home sürümlerde
  de açılır. Şifreli sürücüyü yalnızca Windows açabilir.)
- Claude açılınca /login yaz, "Claude account with subscription" seç (API değil).
- Başkasının bilgisayarındaysan giriş bağlantısını tarayıcının gizli
  penceresinde aç: o tarayıcı başkasının hesabıyla açık olabilir.

GÜNCELLEME
- Guncelle.bat'a çift tıkla. Otomatik güncelleme kapalı (bilgisayara yazmasın diye).

NE NEREDE
- bin\       Claude Code programı
- git\       Taşınabilir Git (Claude'un komut çalıştırabilmesi için)
- home\      Ayarlar ve giriş bilgisi  -> hesabın burada
- calisma\   Varsayılan çalışma klasörü
- temp\      Geçici dosyalar (Claude kapanınca silinir)
- araclar\   Başlatıcının yardımcı dosyaları

DİKKAT
- Claude açıkken sürücüyü çekme.
- Takılan bilgisayar 64-bit Windows olmalı ve internete bağlı olmalı.
- Herkes kendi hesabıyla giriş yapmalı. Girişli sürücünü kimseye verme;
  verirsen senin hesabını kullanır. Şifresiz sürücü kaybolursa da aynı risk var.
- Claude, seçtiğin klasördeki dosyaları okuyabilir ve senin onayınla değiştirebilir.
  Bu değişiklikler o bilgisayarda kalır; giden yalnızca Claude, ayarların ve girişin olur.
- Windows yine de "bu USB takıldı / bu program çalıştı" gibi küçük sistem kayıtları tutar.
'@

# ----------------------------------------------------------------------------
#  Kurulum
# ----------------------------------------------------------------------------

$kod = 0
$tmpdir = $null
try {
    EkranAc
    Write-Host ''
    Yaz '  Claude Code''u USB belleğe / harici diske kurar. Taktığın her Windows bilgisayarda kendi'
    Yaz '  hesabınla çalışır; çıkarınca bilgisayarda ayar ya da giriş bilgisi kalmaz.'
    Yaz '  (Resmi bir Anthropic ürünü değildir. Programlar resmi kaynaklardan indirilir.)' 'DarkGray'

    if (-not [Environment]::Is64BitOperatingSystem) { throw '64-bit Windows gerekiyor.' }

    # --- Kurulum yeri ---
    $hedef = $env:KURULUM_HEDEF_ARG
    if (-not $hedef) {
        Baslik 'Sürücü seçimi'
        $sys = $env:SystemDrive.Substring(0,1)
        $liste = @(Get-Volume | Where-Object { $_.DriveLetter -and "$($_.DriveLetter)" -ne $sys -and "$($_.DriveType)" -in 'Removable','Fixed' -and $_.Size -gt 0 } | Sort-Object DriveLetter | ForEach-Object {
            $v = $_
            $bus = try { [string](Get-Disk -Number (Get-Partition -DriveLetter $v.DriveLetter -ErrorAction Stop).DiskNumber -ErrorAction Stop).BusType } catch { '?' }
            [pscustomobject]@{
                Harf       = "$($v.DriveLetter):"
                Ad         = $v.FileSystemLabel
                Bicim      = $v.FileSystem
                'Boyut GB' = [math]::Round($v.Size/1GB,1)
                'Bos GB'   = [math]::Round($v.SizeRemaining/1GB,1)
                Baglanti   = $bus
            }
        })
        if ($liste.Count -eq 0) { throw 'Kurulabilecek sürücü bulunamadı. USB belleği/diski takıp tekrar dene.' }
        $liste | Format-Table -AutoSize | Out-String | Write-Host
        Yaz '    "Baglanti" sütununda USB yazanlar takılıp çıkarılabilen sürücülerdir.' 'DarkGray'
        while ($true) {
            $h = (Read-Host ' [?] Kurulacak sürücünün harfini yaz (örnek: E)').Trim().TrimEnd(':').ToUpperInvariant()
            if ($h -and ($liste | Where-Object { $_.Harf -eq "$($h):" })) { break }
            Mesaj '!' 'Listede olmayan bir harf yazdın, tekrar dene.'
        }
        $hedef = "$($h):\ClaudeTasinabilir"
    }
    $hedef = [IO.Path]::GetFullPath($hedef.Trim().Trim('"')).TrimEnd('\')
    if ($hedef.Length -le 3) { throw 'Kurulum için sürücü kökü değil, bir klasör ver (örnek: E:\ClaudeTasinabilir).' }

    $harf = $hedef.Substring(0,1)
    $surucu = Get-PSDrive -Name $harf -PSProvider FileSystem -ErrorAction SilentlyContinue
    if (-not $surucu) { throw "$($harf): sürücüsü bulunamadı." }
    $varOlan = Test-Path (Join-Path $hedef 'bin\claude.exe')
    if (-not $varOlan -and $surucu.Free -lt 1.5GB) { throw 'Sürücüde yeterli boş yer yok (en az 1,5 GB gerekiyor).' }

    Baslik 'Özet'
    Mesaj '*' "Kurulum yeri: $hedef"
    if ($varOlan) { Mesaj '!' 'Bu klasörde zaten kurulum var: program ve başlatıcılar yenilenecek, giriş bilgin ve ayarların (home klasörü) korunacak.' }
    Mesaj '*' 'İndirilecekler:'
    Yaz '      - Claude Code  (yaklaşık 300 MB)  kaynak: downloads.claude.ai'
    Yaz '      - PortableGit  (yaklaşık 65 MB)   kaynak: github.com/git-for-windows'
    if (-not (Sor ' [?] Devam edilsin mi?')) { Mesaj '!' 'İptal edildi, hiçbir şey değiştirilmedi.'; return }

    foreach ($d in 'bin','araclar','calisma','home\.claude','home\AppData\Roaming','home\AppData\Local','temp') {
        New-Item -ItemType Directory -Force (Join-Path $hedef $d) | Out-Null
    }
    # İndirme klasörü bilgisayarın geçici klasöründe; kurulum bitince (hata olsa da) silinir.
    # Bilgisayarda yer azsa (yaklaşık 1 GB gerekir) sürücünün kendi temp klasörü kullanılır.
    $yerelBos = 0L
    try { $yerelBos = (New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($YEREL_TEMP))).AvailableFreeSpace } catch {}
    if ($yerelBos -ge 1.5GB) {
        $tmpdir = Join-Path $YEREL_TEMP ('tasinabilir-claude-' + [guid]::NewGuid().ToString('N'))
    } else {
        Mesaj '!' 'Bilgisayarda geçici dosyalar için yeterli yer yok; doğrudan sürücüye indirilecek (daha yavaş).'
        $tmpdir = Join-Path $hedef 'temp\kurulum'
    }
    New-Item -ItemType Directory -Force $tmpdir | Out-Null

    # Kurulum sırasında da her şey sürücüye yazılsın
    $env:HOME = Join-Path $hedef 'home'
    $env:USERPROFILE = $env:HOME
    $env:APPDATA = Join-Path $hedef 'home\AppData\Roaming'
    $env:LOCALAPPDATA = Join-Path $hedef 'home\AppData\Local'
    $env:TEMP = Join-Path $hedef 'temp'
    $env:TMP = $env:TEMP
    $env:CLAUDE_CONFIG_DIR = Join-Path $hedef 'home\.claude'
    $env:DISABLE_AUTOUPDATER = '1'

    # --- 1/4 Claude Code ---
    Baslik '1/4 Claude Code'
    $base = 'https://downloads.claude.ai/claude-code-releases'
    $ver = (Invoke-RestMethod "$base/latest").ToString().Trim()
    if ($ver -notmatch '^\d+\.\d+\.\d+') { throw 'Claude Code sürüm bilgisi alınamadı (sunucuya ulaşılamıyor ya da bölgende kullanılamıyor olabilir).' }
    $bin = Join-Path $hedef 'bin\claude.exe'
    $mevcut = ''
    if (Test-Path $bin) { try { $mevcut = ((& $bin --version) -split ' ')[0] } catch {} }
    if ($mevcut -eq $ver) {
        Mesaj '+' "Claude Code zaten en yeni sürümde ($ver)."
    } else {
        $sum = (Invoke-RestMethod "$base/$ver/manifest.json").platforms.'win32-x64'.checksum
        if (-not $sum) { throw 'Claude Code doğrulama bilgisi alınamadı.' }
        Mesaj '*' "Claude Code $ver indiriliyor (yaklaşık 300 MB)..."
        $yeni = Join-Path $tmpdir 'claude.exe'
        Indir "$base/$ver/win32-x64/claude.exe" $yeni
        if ((Get-FileHash $yeni -Algorithm SHA256).Hash.ToLowerInvariant() -ne $sum) { throw 'İndirilen Claude Code dosyası doğrulanamadı (SHA256 tutmuyor).' }
        $imza = Get-AuthenticodeSignature $yeni
        if ($imza.Status -ne 'Valid' -or $imza.SignerCertificate.Subject -notmatch 'Anthropic') { throw 'Claude Code dosyasının dijital imzası geçerli değil.' }
        Mesaj '+' 'SHA256 ve Anthropic imzası doğrulandı.'
        Mesaj '*' 'Sürücüye kopyalanıyor...'
        $binYeni = "$bin.yeni"
        Tasi $yeni $binYeni
        try {
            if (Test-Path $bin) { Remove-Item $bin -Force }
            Move-Item $binYeni $bin
        } catch {
            Remove-Item $binYeni -Force -ErrorAction SilentlyContinue
            throw 'Eski claude.exe değiştirilemedi. Claude Code açıksa kapatıp kurulumu tekrar çalıştır.'
        }
        Mesaj '+' "Claude Code $ver kuruldu."
    }

    # --- 2/4 PortableGit ---
    Baslik '2/4 Taşınabilir Git'
    $gitDir = Join-Path $hedef 'git'
    $gitTamam = Join-Path $gitDir '.kurulum-tamam'
    if (Test-Path $gitTamam) {
        Mesaj '+' 'Git zaten kurulu, atlanıyor.'
    } else {
        if (Test-Path $gitDir) {
            Mesaj '!' 'Yarım kalmış ya da eski bir Git klasörü bulundu; silinip yeniden kurulacak.'
            Remove-Item $gitDir -Recurse -Force
        }
        $rel = Invoke-RestMethod 'https://api.github.com/repos/git-for-windows/git/releases/latest' -Headers @{ 'User-Agent' = 'tasinabilir-claude-kurulum' }
        $asset = $rel.assets | Where-Object { $_.name -match '^PortableGit-.*-64-bit\.7z\.exe$' } | Select-Object -First 1
        if (-not $asset) { throw 'PortableGit dosyası bulunamadı.' }
        $gsum = $null
        if ("$($asset.digest)" -match '^sha256:([0-9a-f]{64})$') { $gsum = $Matches[1] }
        if (-not $gsum) {
            $satir = ($rel.body -split "`n") | Where-Object { $_ -match [regex]::Escape($asset.name) } | Select-Object -First 1
            if ($satir -match '([0-9a-fA-F]{64})') { $gsum = $Matches[1].ToLowerInvariant() }
        }
        if (-not $gsum) { throw 'PortableGit doğrulama bilgisi bulunamadı.' }
        Mesaj '*' "$($asset.name) indiriliyor ($([math]::Round($asset.size/1MB)) MB)..."
        $gexe = Join-Path $tmpdir $asset.name
        Indir $asset.browser_download_url $gexe
        if ((Get-FileHash $gexe -Algorithm SHA256).Hash.ToLowerInvariant() -ne $gsum) { throw 'İndirilen PortableGit dosyası doğrulanamadı (SHA256 tutmuyor).' }
        if ((Get-AuthenticodeSignature $gexe).Status -ne 'Valid') { throw 'PortableGit dosyasının dijital imzası geçerli değil.' }
        Mesaj '+' 'SHA256 ve imza doğrulandı.'
        Mesaj '*' 'Açılıyor (yaklaşık 1 dakika, 7-Zip penceresi açılır)...'
        $gitAcik = Join-Path $tmpdir 'git'
        $p = Start-Process -FilePath $gexe -ArgumentList "-o`"$gitAcik`"", '-y' -Wait -PassThru
        if ($p.ExitCode -ne 0 -or -not (Test-Path (Join-Path $gitAcik 'bin\bash.exe'))) { throw 'PortableGit açılamadı.' }
        Remove-Item $gexe -Force -ErrorAction SilentlyContinue
        Mesaj '*' 'Sürücüye kopyalanıyor. Binlerce küçük dosya var: yavaş USB belleklerde 10-30 dakika sürebilir.'
        Tasi $gitAcik $gitDir
        if (-not (Test-Path (Join-Path $gitDir 'bin\bash.exe'))) { throw 'Git sürücüye kopyalanamadı.' }
        [IO.File]::WriteAllText($gitTamam, "$($rel.tag_name)`r`n")
        Mesaj '+' "Git $($rel.tag_name) kuruldu."
    }

    # --- 3/4 Başlatıcılar ---
    Baslik '3/4 Başlatıcı dosyaları'
    DosyaYaz (Join-Path $hedef 'araclar\ortam.bat')     $ORTAM_BAT
    DosyaYaz (Join-Path $hedef 'araclar\guncelle.ps1')  $GUNCELLE_PS1
    DosyaYaz (Join-Path $hedef 'araclar\logo.ps1')      $LOGO_PS1
    DosyaYaz (Join-Path $hedef 'araclar\muz.txt')       $MUZ
    DosyaYaz (Join-Path $hedef 'araclar\pouch.txt')     ($POUCH + "`n" + $ALTYAZI1 + "`n" + $ALTYAZI2) -Bom
    DosyaYaz (Join-Path $hedef 'Baslat.bat')            $BASLAT_BAT
    DosyaYaz (Join-Path $hedef 'Guncelle.bat')          $GUNCELLE_BAT
    DosyaYaz (Join-Path $hedef 'BENIOKU.txt')           $BENIOKU_TXT -Bom
    Mesaj '+' 'Baslat.bat, Guncelle.bat, BENIOKU.txt ve yardımcı dosyalar yazıldı.'

    # --- 4/4 Kontrol ---
    Baslik '4/4 Kontrol'
    $surum = (& $bin --version) -join ' '
    if ($surum -notmatch '^\d+\.\d+\.\d+') { throw "Claude Code çalıştırılamadı: $surum" }
    $bash = (& (Join-Path $gitDir 'bin\bash.exe') --noprofile --norc -c 'echo ok') -join ''
    if ($bash -ne 'ok') { throw 'Git Bash çalıştırılamadı.' }
    Mesaj '+' "Claude Code çalışıyor: $surum"
    Mesaj '+' 'Git Bash çalışıyor.'

    Baslik 'KURULUM TAMAM'
    Mesaj '+' "Klasör: $hedef"
    Yaz ''
    Yaz '  Sonraki adımlar:' 'White'
    Yaz '   1. (Önerilir) Sürücüyü BitLocker ile şifrele - GİRİŞ YAPMADAN ÖNCE:'
    Yaz '      Dosya Gezgini > sürücüye sağ tık > "BitLocker''ı aç" > "Parola kullan".'
    Yaz '      Kurtarma anahtarını bu sürücüye değil, başka bir yere kaydet.'
    Yaz '      (Windows Pro gerekir. Şifreli sürücüyü yalnızca Windows açabilir.)'
    Yaz "   2. $hedef\Baslat.bat dosyasına çift tıkla."
    Yaz '   3. /login yaz ve "Claude account with subscription" seç.'
    Yaz ''
    Yaz '  Ayrıntılar BENIOKU.txt dosyasında.' 'DarkGray'
    if ($etkilesimli -and (Sor ' [?] Klasörü açayım mı?')) { Start-Process explorer.exe $hedef }
}
catch {
    Write-Host ''
    Mesaj 'x' "HATA: $($_.Exception.Message)"
    Mesaj 'x' 'Kurulum tamamlanamadı. İnternet bağlantını kontrol edip tekrar dene.'
    $kod = 1
}
finally {
    EkranKapat
    if ($tmpdir -and (Test-Path $tmpdir)) { Remove-Item $tmpdir -Recurse -Force -ErrorAction SilentlyContinue }
}
exit $kod
