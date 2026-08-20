# Hướng Dẫn & Giải Thích Code Template: Door Supplies Online

File này giúp bạn (và các lập trình viên/người tùy chỉnh sau này) hiểu rõ cách hoạt động của template `invoice.liquid` trong thư mục này. Mẫu hóa đơn này được thiết kế dựa trên logic chuẩn của Magestore Order Printer nhưng giao diện được tuỳ biến riêng biệt.

---

## 1. Khởi Tạo Biến (Variables Initialization)
Ở ngay vùng đầu của thẻ `invoice.liquid`, bạn sẽ thấy đoạn code này:
```liquid
{% assign settingDateTimeFormat = templateSettings.order_config.timeFormat | ms_liquid_date_format %}
{% assign dateTimeFormat = settingDateTimeFormat | default: "%b %d, %Y" %}
{% assign templateLogo = templateSettings.heading_config.logoUrl | default: logoUrl %}
{% assign pageId = documentId %}
{% assign total = orderTotal %}
{% assign lineItems = invoice.lineItems %}
```
**Ý nghĩa:**
* Tạo thói quen gọi dữ liệu chuẩn xác trước khi in ra HTML.
* `pageId = documentId`: Dấu hiệu cực kỳ quan trọng. Magestore dùng sinh ra các mã ID động (ví dụ 317, 318...) cho mỗi khung hóa đơn nếu bạn in hàng loạt. Phải gán nó vào `pageId` để dùng cho cấu trúc CSS chung.
* `templateLogo`: Ưu tiên lấy logo người dùng tải lên từ cấu hình (schema app), nếu không có thì lấy logo cơ bản.
* `lineItems`, `total`: Đường dẫn tắt để gọi dữ liệu bảng hàng hóa hoặc tính toán tổng tiền.

---

## 2. Phần Khung CSS & ID Scoping (Giới Hạn CSS)

Toàn bộ CSS trong thẻ `<style>` đều có tiền tố `#{{ pageId }}` (ví dụ: `#{{ pageId }} .ds-container`).
* **Mục đích:** Khi in 10 tờ hóa đơn khác nhau trên 1 phiên trình duyệt PDF, các CSS của các mẫu sẽ không "đánh nhau". Thuộc tính class `.ds-container` chỉ tác động đúng vào hóa đơn chứa `pageId` đó.

* **Khoảng cách chống sát viền:**
  ```css
  #{{ pageId }}.ds-container {
      padding: 50px 60px;
  }
  ```
  Nhờ dòng này, PDF của bạn khi xuất ra sẽ có vùng đệm trắng (margin) trên dưới 50px, trái phải 60px an toàn.

* **Khung Logo (Kích cỡ khung vàng):**
  ```css
  #{{ pageId }} .ds-logo {
      width: 320px; 
      height: 140px; 
  }
  #{{ pageId }} .ds-logo img {
      object-fit: contain;
  }
  ```
  Giới hạn cứng kích thước hiển thị của Logo. Thuộc tính `object-fit: contain` đảm bảo hình ảnh bên trong luôn nằm trọn vẹn, không bị cắt xén dù ảnh gốc là chữ nhật hay hình vuông.

---

## 3. Bố Cục HTML (Cấu trúc giao diện chính)

Giao diện thẻ HTML được chia làm 4 khối rõ ràng theo thứ tự từ trên xuống:

### A. HEADER (`.ds-header`)
* Khối này dùng Flexbox để dàn ra 2 bên. 
* Bên Trái hiển thị hình ảnh Logo. Trừ khi không có Logo url, code sẽ tự làm rỗng để tránh vỡ bố cục thay vì hiển thị chữ đỏ báo lỗi.
* Bên Phải là Cụm mã vạch Barcode (được sinh bằng lệnh `ms_barcode`), cùng text ngày tháng tạo hóa đơn.

### B. INFO GRID (Địa chỉ & Khách hàng ` .ds-info-grid`)
Khối thiết lập bằng tính năng Grid của CSS (`grid-template-columns: 35% 35% 30%`):
1. **Cột 1 (35%):** Địa chỉ người nhận (Shipping Address).
2. **Cột 2 (35%):** Dữ liệu khách đặt mua (Customer). Mã Liquid sẽ ưu tiên quét thông tin Default Address, nếu thiếu mới lấy Shipping Address bù vào.
3. **Cột 3 (30%):** Phương thức thanh toán & Vận chuyển (Tự động canh lề phải để giống template tĩnh).

### C. BẢNG SẢN PHẨM (`.ds-table-container`)
* Vòng lặp `{% for item in lineItems %}` được sử dụng để duyệt qua tất cả sản phẩm.
* Cột ITEMS được thiết kế dùng flexbox `ds-item-flex` để chứa một tấm ảnh Thumbnail (`.ds-item-image img`) sát liền với Tên sản phẩm. 
* Nếu sản phẩm không có ảnh đại diện, một icon SVG xám hình hộp sẽ tự động làm thế thân.

### D. TOTALS & FOOTER
* Giống bảng hóa đơn gốc, khung tổng tiền (`.ds-totals-wrapper`) tự ép về bên phải. Dòng **`TOTAL (GBP)`** và **`Total paid`** được bôi đậm (bold) và đóng khung gạch ngang 2 đầu.
* Khung Footer ép căn giữa (text-align: center) in ra thông tin doanh nghiệp được điền trong phần cài đặt Schema.

Hy vọng tài liệu này giúp bạn nắm bắt hoàn toàn 100% flow code đang sử dụng để dễ dàng tùy ý sửa đổi font size, màu sắc về sau!

---

## 4. Giải Thích Đoạn Code Tính Toán Số Cột (column_count)

Trong các template thường có một đoạn code đếm số lượng cột động dựa trên cài đặt (`templateSettings`):

```liquid
{% assign column_count = 1 %}

{% if templateSettings.product_config.isShowProductImage %}
  {% assign column_count = column_count | plus: 1 %}
{% endif %}
...
```

Đoạn code này là một kỹ thuật phổ biến để **tính toán linh hoạt tổng số cột** sẽ được hiển thị trong bảng chi tiết sản phẩm. 
Mục đích chính là đếm xem người dùng đã bật (hiển thị) bao nhiêu thông tin trong phần cài đặt, từ đó giao diện có thể tự động điều chỉnh độ rộng hoặc gộp cột (ví dụ dùng cho thuộc tính `colspan` trong thẻ `<td>` hoặc `<th>`) cho phù hợp.

**Chi tiết cách hoạt động:**
1. **Khởi tạo:** `{% assign column_count = 1 %}` tạo ra biến `column_count` gán mặc định là `1` (dành cho cột Tên Sản Phẩm luôn luôn hiển thị).
2. **Kiểm tra cài đặt:** Các câu lệnh `{% if templateSettings.product_config.isShow... %}` kiểm tra từng cài đặt có bật (`true`) hay không.
3. **Cộng dồn:** Nếu cài đặt được bật, biến `column_count` sẽ được cộng thêm `1` bằng filter `| plus: 1` (`{% assign column_count = column_count | plus: 1 %}`).

Kết thúc đoạn code, `column_count` sẽ là tổng số cột thực tế. Nó thường được sử dụng ở các dòng tổng cộng (Subtotal, Total) ở phía dưới cùng của bảng để tính `colspan`, giúp bố cục bảng không bao giờ bị vỡ dù bạn bật/tắt cột nào:

```html
<tr>
  <td colspan="{{ column_count | minus: 1 }}">Subtotal:</td>
  <td>$100.00</td>
</tr>
```

---

## 5. Giải Thích Đoạn Code Tối Ưu Tải Resource (Fonts & CSS)

Đoạn mã HTML chứa các thẻ `<link>` này là một tập hợp các kỹ thuật tối ưu hóa tốc độ tải trang (Web Performance Optimization), đặc biệt dùng để tải **Font chữ** và **Thư viện Bootstrap CSS**:

### 5.1. Kỹ Thuật Preconnect (Kết nối trước) cho Google Fonts
```html
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
```
* **Mục đích:** Thông báo cho trình duyệt biết rằng trang web này chắc chắn sẽ cần tải file từ hai tên miền này (`googleapis` và `gstatic`). Trình duyệt sẽ chủ động khởi tạo các thiết lập kết nối (như DNS lookup, TCP, TLS handshake) từ rất sớm ngay trong nền. Khi trang web thực sự cần tải font, kết nối đã sẵn sàng giúp giảm đáng kể độ trễ.

### 5.2. Kỹ Thuật Preload (Tải trước không chặn Render) cho Bootstrap CSS
```html
<link rel="preload" href="https://cdn.jsdelivr.net/..." as="style" onload="this.rel='stylesheet'" ...>
```
* **`rel="preload" as="style"`**: Ra lệnh cho trình duyệt bắt tay vào tải file CSS này về ngay lập tức (ưu tiên cao), nhưng **chưa áp dụng ngay** vào trang (không làm treo/block quá trình render HTML).
* **`onload="this.rel='stylesheet'"`**: Ngay khi file CSS được tải xong, nó tự biến đổi thẻ tải trước này thành thẻ `<link rel="stylesheet">` bình thường để bắt đầu áp dụng giao diện. Đây là một thủ thuật kinh điển để tải CSS bất đồng bộ (Asynchronous CSS).

### 5.3. Kỹ Thuật Fallback (Dự phòng) khi CDN lỗi
```html
<link rel="stylesheet" href="https://cdn.jsdelivr.net/..." ... onerror="this.href='/public/assets/bootstrap/bootstrap.min.css'; this.integrity=''; this.onerror=null;">
```
* Đây là lớp phòng thủ kiên cố. Mặc định nó gọi Bootstrap từ máy chủ CDN.
* **Sự kiện `onerror`**: Nếu máy chủ CDN (`jsdelivr`) bị sập, bị lỗi mạng chặn CDN,... sự kiện `onerror` sẽ ngay lập tức được kích hoạt. Đoạn JavaScript bên trong sẽ đổi đường dẫn `href` sang một file CSS nội bộ dự phòng đã được lưu sẵn trên server của dự án (`/public/assets/...`) để cứu nguy, đảm bảo hóa đơn không bao giờ bị vỡ giao diện.

### 5.4. Khai Báo Các Font Chữ Cần Dùng
```html
<link href="https://fonts.googleapis.com/css2?family=Roboto:...&display=swap" rel="stylesheet">
```
* Cuối cùng là link tải chính thức bộ thư viện các Font chữ mà dự án sử dụng.
* **`&display=swap`**: (Thuộc tính rất quan trọng) Lệnh này bảo trình duyệt: *"Cứ hiển thị văn bản bằng font hệ thống cơ bản đi cho người dùng đọc được chữ đã. Khi nào file font đẹp của Google tải xong thì chớp tráo đổi (swap) lại"*. Điều này chống được hiện tượng chữ bị tàng hình (màn hình trắng) khi mạng yếu.
