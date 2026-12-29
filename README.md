# Rainmio

App âm thanh ru ngủ của 14 nước, chạy không cần mạng. Tên gói: `com.kythuatso.rainmio`.

## Dựng app trên GitHub
1. Đưa toàn bộ thư mục này lên nhánh `main` của repo, kể cả thư mục ẩn `.github`.
2. GitHub tự dựng. Lấy `rainmio.apk` trong mục **Releases** để cài thử.
3. Muốn có `rainmio.aab` cho Google Play, thêm 4 secret giống các app khác: `ANDROID_KEYSTORE_BASE64`,
   `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.

## Quảng cáo
Thêm trong Settings > Secrets and variables > Actions > **Variables**: `ADMOB_APP_ID`, `ADMOB_BANNER_ID`, `ADMOB_REWARDED_ID`.
Chưa có thì app không hiện quảng cáo và mở sẵn mọi âm thanh.

- Banner nhỏ 320x50 ở chân màn hình, tách khỏi các nút bấm.
- Một video có thưởng mở một nước (hoặc một âm thanh) trong 24 giờ. Đổi thời gian ở `unlockFor` trong `lib/store.dart`.
- Âm thanh cơ bản và nước của người dùng luôn miễn phí. Không tải được video thì app mở miễn phí.

## Âm thanh
Mọi âm thanh do `tool/make_sounds.py` tổng hợp, không dùng bản thu hay mẫu của ai.
Đổi độ dài một âm thanh thì sửa cả số giây trong `lib/data.dart`.

## Khai báo trên Google Play
- Foreground service: chọn **Media playback** (phát nhạc khi tắt màn hình), Google sẽ yêu cầu video minh họa.
- App có quảng cáo, có dùng ID quảng cáo.
- Trang chính sách quyền riêng tư: app mở `https://ngoquocchung-gif.github.io/rainmio/<ngôn ngữ>/privacy-policy.html`.
  Cần tạo các trang này trước khi phát hành.
- Tên và mô tả ngắn 8 ngôn ngữ: `store/listing.py`. Ảnh: `store/icon-512.png`, `store/feature-1024x500.png`.
