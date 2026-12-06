# PayPayUpdateBP

> [!CAUTION]
> **PayPayUpdateBPは、生成AIとの対話を通じたバイブコーディングで開発しています。**
> **コードとドキュメントにはAI生成のコード・文章が含まれます。**

iOS 15のPayPayで、アップデート要求と更新案内を回避するTweakです。

## インストール

1. [リリースページ](https://github.com/shima0625/PayPayUpdateBP/releases/latest)からdebファイルをダウンロードします。
2. Sileoなどでdebをインストールします。
3. AppスイッチャーでPayPayを終了し、開き直します。

対象はPayPay 5.16.0で、iOS 15のrootless脱獄とElleKitが必要です。
iPhone 6s・iOS 15.8.5・PayPay 5.16.0で、起動と更新案内の回避を確認しています。

## アンインストール

Sileoなどから「PayPayUpdateBP」を削除し、PayPayを開き直します。

起動時に問題が起きた場合は、SSHからroot権限で次のコマンドを実行するとTweakを無効化できます。

```sh
mv /var/jb/usr/lib/TweakInject/PayPayVersionCompat.plist /var/jb/usr/lib/TweakInject/PayPayVersionCompat.plist.disabled
```

## 開発資料

[実装・ビルド手順・関連プロジェクト](BUILD.md)

[MITライセンス](LICENSE)で公開しています。
