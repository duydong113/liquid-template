# Giải thích tính năng Custom Query (Raw Query) trong Liquid Template

Tính năng này cho phép bạn lấy thêm các dữ liệu tùy chỉnh từ **Shopify Admin GraphQL API** và hiển thị chúng trực tiếp vào Liquid template. 

Luồng hoạt động sẽ bao gồm 2 bước chính:
1. **Khai báo query** (ở tab Custom query)
2. **Sử dụng dữ liệu** (ở tab Liquid)

---

## Bước 1: Viết truy vấn (Write Query)
Tại tab **Custom query**, bạn sẽ viết một đoạn mã GraphQL để lấy các trường (fields) dữ liệu mà bạn cần.

**Quy tắc bắt buộc:** Bất kỳ trường dữ liệu nào bạn muốn hiển thị ở file Liquid thì **đều phải được khai báo trước** ở trong câu truy vấn này.

**Ví dụ lấy số PO (Purchase Order Number):**
```graphql
query MyQuery($id: ID!) {
  order(id: $id) {
    id
    poNumber
  }
}
```

## Bước 2: Sử dụng giá trị trong Liquid (Use Query Values)
Sau khi đã khai báo thành công, bạn sẽ sử dụng biến `custom` để gọi các giá trị này ra file Liquid. 

Biến `custom` ở đây đóng vai trò đại diện trực tiếp cho node chính của truy vấn (thường là `order` hoặc `draftOrder`).

✅ **Cách viết ĐÚNG:** Gọi trực tiếp tên trường ngay sau `custom`.
```liquid
{{ custom.poNumber }}
```

❌ **Cách viết SAI:** Gọi kèm theo node chính (sẽ gây lỗi vì thừa).
```liquid
{{ custom.order.poNumber }} 
{{ custom.draftOrder.poNumber }}
```

---

## Một số ví dụ áp dụng thực tế (Examples)

### 1. Hiển thị thông tin Metafields của đơn hàng
Bạn có thể dùng query để gọi ra danh sách các metafields, sau đó dùng vòng lặp `for` trong Liquid để in chúng ra.

**Liquid Template:**
```liquid
{% for mf in custom.metafields.nodes %}
  <div>
    <b>{{ mf.key }}</b>
    <p>{{ mf.value }}</p>
  </div>
{% endfor %}
```

### 2. Hiển thị Số tiền giảm giá (Discount Amount)
Tương tự, bạn lấy dữ liệu từ trường `discountApplications` trong query, rồi duyệt vòng lặp để lấy ra số tiền giảm giá.

**Liquid Template:**
```liquid
{% for discount in custom.discountApplications.nodes %}
  <p>Discount amount: {{ discount.value.amount }}</p>
{% endfor %}
```

---

## 📌 Tóm tắt lưu ý quan trọng:
1. Đối tượng `custom` là đại diện cho chính node gốc của query (`order` hoặc `draftOrder`). Do vậy hãy gọi `custom.tên_trường` thay vì `custom.order.tên_trường`.
2. Phải đảm bảo khai báo trường muốn dùng trong tab Custom Query thì tab Liquid mới có thể gọi ra được dữ liệu đó.
