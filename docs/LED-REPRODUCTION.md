# 別の Windows PC で LED 単体テストを再現する

[Issue #5](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/5) の比較用手順。Windows x64 と Git for Windows を用意する。基板、CS+、元の PC の生成物は不要。

**コピー方法**　GitHub で各コード枠の右上にあるコピーアイコンを押し、同じ Windows PowerShell 5.1 に枠ごとに貼り付けて Enter を押す。コードの書き換えは不要。赤いエラーが出たら次の枠に進まない。固定版にはこの手順書が含まれないので、オフライン試験が終わるまでこのページを開いておく。

## 1. 親と子を新規取得する

短いパスの書込み可能なフォルダで端末を開く。新規フォルダ led5 を作成し、親と子の版を自動で照合する。

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $PSVersionTable.PSVersion.ToString()
    git --version
    if ($LASTEXITCODE) { throw 'Git を確認してください' }
    if (Test-Path led5) { throw 'led5 が存在します。別の場所で実行してください' }
    git clone https://github.com/grace2riku/RX-mtkernel_3_lab.git led5
    if ($LASTEXITCODE) { throw 'clone 失敗' }
    Set-Location led5
    $parent = 'a800d8fbc0252f790d4ace3c54b6cb7d0781f6fb'
    $child = '3ac7535be98d93e302456bd3be69d2aca57fb207'
    git switch --detach $parent
    if ($LASTEXITCODE) { throw '親の版を取得できません' }
    git submodule update --init --checkout
    if ($LASTEXITCODE) { throw '子の取得失敗' }
    if ((git rev-parse HEAD) -ne $parent -or (git rev-parse HEAD:RX-mtkernel_3) -ne $child -or (git -C RX-mtkernel_3 rev-parse HEAD) -ne $child) { throw '版が一致しません' }
    "親 $parent"
    "子 $child"
    git status --short
}
```

親と子の SHA が表示され、その後に変更が表示されなければ次へ進む。

## 2. ツールを準備する

[WinLibs の配布ページ](https://github.com/brechtsanders/winlibs_mingw/releases/tag/11.5.0posix-12.0.0-ucrt-r1) の winlibs-x86_64-posix-seh-gcc-11.5.0-mingw-w64ucrt-12.0.0-r1.zip を短いパスに展開する。次の枠を貼り付け、入力を求められたら展開先の mingw64 内の bin フォルダのパスを貼り付ける。PATH の変更はこの端末だけに有効。

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $bin = (Read-Host 'WinLibs の mingw64\bin のパス').Trim('"')
    foreach ($tool in 'gcc','g++','cmake','ctest','ninja') {
        if (!(Test-Path -LiteralPath (Join-Path $bin "$tool.exe"))) { throw "$tool.exe がありません" }
    }
    $env:Path = "$bin;$env:Path"
    foreach ($cc in 'gcc','g++') {
        $target = & $cc -dumpmachine
        "$cc $target"
        if ($target -ne 'x86_64-w64-mingw32') { throw 'ターゲットが違います' }
    }
    gcc --version
    g++ --version
    cmake --version
    ctest --version
    ninja --version
}
```

基準は GCC／G++ 11.5.0、CMake／CTest 3.30.1、Ninja 1.12.1。

## 3. オンラインで初回ビルドする

GoogleTest と FFF の ZIP を取得して SHA-256 を照合し、Ninja で Debug ビルドして CTest を実行する。

```powershell
& {
    powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File scripts/Setup-HostTests.ps1
    if ($LASTEXITCODE) { throw "依存取得失敗 $LASTEXITCODE" }
    Get-ChildItem artifacts/host/cache -Filter *.zip -Name
    powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File scripts/Test-Host.ps1 -BuildName first
    "初回の終了コード $LASTEXITCODE"
}
```

終了コード 0 と CTest 2/2 合格を確認し、次の枠で XML を確認する。

## 4. XML を確認する（初回とオフラインの各回）

今回の出力にある GoogleTest XML 行のフォルダパスを控える。次の枠を実行し、入力を求められたらそのパスを貼り付ける。

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $dir = (Read-Host '今回の XML フォルダ').Trim('"')
    foreach ($file in 'host_smoke.xml','host_led.xml') {
        [xml]$xml = Get-Content -LiteralPath (Join-Path $dir $file) -Raw -Encoding UTF8
        $file
        $xml.testsuites | Select-Object tests,failures,errors,disabled | Format-Table
        $xml.SelectNodes('/testsuites/testsuite/testcase') | Select-Object classname,name,status,result | Format-Table
    }
}
```

元の PC では初回とキャッシュ利用時の両方で次の4件が合格した。各 XML の failures、errors、disabled はすべて 0。全ケースが run / completed で、次の名前と件数に過不足がないことを確認する。

| XML | 件数 | classname.name |
| --- | ---: | --- |
| host_smoke.xml | 1 | ForwardTest.WritesValueOnce |
| host_led.xml | 3 | LedTest.TurnsOnThenOff、LedTest.KeepsOffOnError、LedTest.RetriesOnNextStep |

## 5. オフラインで新規ビルドする

初回の ZIP 2件を残し、Wi-Fi や有線 LAN の接続を切る。手順 3 は再実行しない。次の枠は毎回新しいビルド先を使う。

```powershell
& {
    $build = "cached-$([guid]::NewGuid())"
    powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File scripts/Test-Host.ps1 -BuildName $build
    "オフラインの終了コード $LASTEXITCODE"
}
```

終了コード 0 と CTest 2/2 合格を確認する。**手順 4 の枠をもう一度コピー**し、オフライン実行で表示された新しい XML フォルダを指定する。比較後に接続を戻す。

報告には実施日、親子の SHA、PowerShell・Git・GCC・G++・CMake・CTest・Ninja の版、各回のネット接続有無、終了コード、CTest と XML の件数・合否、上表との名前の一致を記す。差があれば該当名、原因、手順の修正内容、新規ビルドでの再確認結果を残す。パスを含む生ログや XML、端末名は公開しない。
