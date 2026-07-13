# Arc Staking - USDC Yield Platform

Bir EVM-uyumlu staking platformu Arc testnet'te. Kullanıcılar USDC yatırabilir ve %12 APY kazanabilirler.

## 📦 İçerikler

- **arc-staking-ui.html** - Web arayüzü (Cloudflare Pages'te yayınlanacak)
- **ArcStaking.sol** - Solidity smart kontratı
- **DEPLOYMENT_GUIDE_TR.md** - Adım adım deployment kılavuzu

## 🚀 Hızlı Başlangıç

### 1. GitHub'a Yükle
```bash
git clone https://github.com/senyousername/arc-staking.git
cd arc-staking
# Dosyaları ekle, commit ve push yap
```

### 2. Cloudflare Pages'te Deploy Et
- GitHub account'ını Cloudflare'e bağla
- `arc-staking` repo'sunu seç
- Build command: (boş)
- Output directory: `/`
- Deploy!

### 3. Smart Kontratı Arc Testnet'te Deploy Et
- Remix IDE'de ArcStaking.sol'ı aç
- Compile et (v0.8.20)
- Arc Testnet RPC'sini ekle
- USDC kontrat adresini gir
- Deploy et

## 📝 Özellikler

✅ MetaMask bağlantısı
✅ USDC stake/unstake
✅ Otomatik reward hesaplaması
✅ %12 APY verim
✅ Responsive UI
✅ Testnet optimized

## 🔗 Linkler

- Web: https://arc-staking.pages.dev
- Arc Network: https://arc.io
- Testnet Faucet: https://arc.io/faucet (1 USDC/gün)

## 💻 Teknoloji Stack

- **Frontend**: HTML5, CSS3, Vanilla JS
- **Blockchain**: Solidity, EVM-compatible
- **Hosting**: Cloudflare Pages (ücretsiz)
- **Testnet**: Arc Testnet

## 📄 Lisans

MIT

---

**Not**: Bu testnet için yazılmıştır. Production kullanımı için denetlenmiş olması gerekir.
