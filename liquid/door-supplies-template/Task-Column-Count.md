## 🎯 Task: Cập Nhật Bảng Sản Phẩm Với Các Cột Mới

**Ngữ cảnh (Scenario):**
Khách hàng vừa yêu cầu bạn thêm hai tùy chọn mới vào schema cài đặt của hóa đơn: "Hiển thị mã SKU" (`isShowProductSKU`) và "Hiển thị khối lượng" (`isShowProductWeight`). Khách hàng muốn hai cột này xuất hiện trong bảng sản phẩm nếu họ tick chọn trong phần cài đặt.

**Yêu cầu bài tập (Your Tasks):**

**Nhiệm vụ 1: Cập nhật logic tính tổng số cột**
Dưới đây là đoạn code hiện tại của bạn. Hãy viết thêm code Liquid để tính toán biến `column_count` bao gồm cả 2 tùy chọn mới là `isShowProductSKU` và `isShowProductWeight`.

```liquid
{% assign column_count = 1 %}

{% if templateSettings.product_config.isShowProductImage %}
  {% assign column_count = column_count | plus: 1 %}
{% endif %}

{% if templateSettings.product_config.isShowProductQuantity %}
  {% assign column_count = column_count | plus: 1 %}
{% endif %}

<!-- ✍️ VIẾT CODE CỦA BẠN VÀO ĐÂY (Thêm logic cho SKU và Weight) -->

```

**Nhiệm vụ 2: Áp dụng vào phần in ra kết quả (Subtotal)**
Bạn đang thiết kế dòng **Subtotal** nằm dưới cùng của bảng. Bạn muốn chữ "Subtotal:" nằm ở bên trái (chiếm toàn bộ các cột thông tin) và giá tiền `$150.00` nằm ở đúng cột cuối cùng bên phải.

Hãy điền code Liquid thích hợp vào vị trí có dấu `???` để giá trị `colspan` thay đổi linh hoạt theo `column_count`.

```html
<tr class="subtotal-row">
  <td colspan="???">
    <strong>Subtotal:</strong>
  </td>
  <td>$150.00</td>
</tr>
```

---

## ✅ Đáp Án (Answer Key)

Dưới đây là đáp án cho bài tập trên để bạn đối chiếu sau khi làm xong nhé!

**Nhiệm vụ 1:** Thêm 2 khối lệnh `if` kiểm tra cài đặt của SKU và Weight để tăng giá trị cho `column_count`.
```liquid
<!-- Thêm logic cho SKU -->
{% if templateSettings.product_config.isShowProductSKU %}
  {% assign column_count = column_count | plus: 1 %}
{% endif %}

<!-- Thêm logic cho Weight -->
{% if templateSettings.product_config.isShowProductWeight %}
  {% assign column_count = column_count | plus: 1 %}
{% endif %}
```

**Nhiệm vụ 2:** Điền code tính toán vào thẻ `colspan`. Vì cột giá tiền `$150.00` đã chiếm mất 1 cột cuối cùng, nên ta phải trừ đi 1 bằng filter `| minus: 1`.

```html
<tr class="subtotal-row">
  <td colspan="{{ column_count | minus: 1 }}">
    <strong>Subtotal:</strong>
  </td>
  <td>$150.00</td>
</tr>
```
