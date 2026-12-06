# 開発資料

## バージョン情報の変更

PayPay 5.16.0の`jp.pay2.app.ios`を対象に、起動中のメモリ上で次の値を変更します。

| 対象 | 変更内容 |
| --- | --- |
| `Client-Version`・`User-Agent` | `5.16.0`を`5.76.1`に置換 |
| 同じヘッダー内のビルド番号 | `5.16.202508041621`を`5.76.202608261200`に置換 |
| 更新案内専用のバージョン取得処理 | `5.76.1`を返す |
| `AppPlatformAppSetting.lastSupportedOSVersion` | `15.0.0`を返す |

ビルド番号`5.76.202608261200`は、このTweakで使う偽装値です。
HTTPヘッダーは`NSMutableURLRequest`の`setValue:forHTTPHeaderField:`で変更します。

更新案内では、`DefaultHomeHalfSheetStorage`が返すアプリのバージョンを比較に使います。
この取得関数をElleKitの`MSHookFunction`で置き換え、arm64のSwift文字列として`5.76.1`を返します。
関数の位置は、実行ファイルの読み込み基点から`0x50f498`です。
適用時にアプリのバージョンと、関数の先頭16バイトを確認します。

## ビルド

必要なものは次のとおりです。

- iOS向けclangとリンカー
- AppleのiPhoneOS SDK
- ldid
- dpkg-deb

```sh
export SDKROOT=/path/to/iPhoneOS.sdk
export PATH=/path/to/ios-toolchain/bin:$PATH
bash build.sh
```

`build/`に署名済みdylibとdebを出力します。
リリース用のビルドにはLinuxのiOS向けclang 11とiPhoneOS 9.3 SDKを使い、iOS 15を対象にしています。

## 関連プロジェクト

- [3DAppVersionSpoofer](https://github.com/0xkuj/3DAppVersionSpoofer): NSBundleが返すアプリのバージョンを偽装するTweakです。
- [iOSVersionSpoofer](https://github.com/Fadexz/iOSVersionSpoofer): iOSのバージョンやUser-Agentの`appver=...`を変更するTweakです。

PayPayUpdateBPは、PayPayの通信ヘッダーと更新案内専用のバージョン情報を変更します。
