# KDE Search Profile

Chỉ mục trước và sau khi dọn, cùng kết quả tìm tên và nội dung.

https://github.com/user-attachments/assets/915f1a78-148f-429f-b43e-ccef83196153

Profile giới hạn chỉ mục Baloo vào Documents, Downloads, Pictures và Videos, theo vị trí do hệ thống khai báo. Nó bỏ qua các thư mục `work` hiện có trong `Documents/Codex` và tên cache phổ biến. KRunner dành truy vấn như `20/11` cho lịch và máy tính. [Trình cài và rollback](install.sh)

## Điều kiện

Cần Fedora KDE Plasma 6 chạy Wayland, KRunner và Baloo đang hoạt động. Chạy trong phiên KDE bằng người dùng desktop, không dùng `sudo`. Profile chỉ áp dụng cho dữ liệu trong home của người dùng đang cài, không chứa dữ liệu hay đường dẫn cá nhân trong repo.

## Cài lại sau khi reset máy

```bash
cd /path/to/kde-search-profile
./install.sh
```

Trình cài tạo backup trước khi sửa profile. Theo mặc định nó không rebuild chỉ mục Baloo, vì vậy có thể cần chờ Baloo cập nhật theo lịch của máy.

## Kiểm tra nhanh

Chạy `balooctl6 config list includeFolders` để xem phạm vi chỉ mục. Trong Dolphin, thử tìm một tài liệu đã biết theo tên hoặc nội dung. Nếu đã cài Quick Calendar, gõ `20/11` vào KRunner để kiểm tra hai kết quả ngày và phép chia.

Nếu cần tạo lại chỉ mục dẫn xuất sau khi đã kiểm tra kỹ thay đổi, có thể chạy tùy chọn hệ thống sau rồi chờ Baloo lập chỉ mục lại

```bash
balooctl6 purge
```

Đây là thao tác tùy chọn, không phải bước cài mặc định.

## Rollback và giới hạn nâng cấp

Repo này dùng rollback tích hợp thay cho `uninstall.sh`

```bash
./install.sh restore
```

Rollback lấy backup đã lưu và gọi lại `updateConfig`. Không tự xoá backup trước khi xác nhận File Search đã trở về hành vi cũ. Khi Plasma, Baloo hoặc metadata provider thay đổi, cần cài lại và kiểm tra các truy vấn ở trên; bản profile hiện tại không cam kết cho layout provider khác.
