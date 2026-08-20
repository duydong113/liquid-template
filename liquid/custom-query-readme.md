# 📖 Hướng Dẫn Sử Dụng Custom Query Trong App Order Printer (Liquid Template)

Tài liệu này hướng dẫn chi tiết cách khai báo và truy xuất dữ liệu bổ sung từ **Shopify Admin GraphQL API** thông qua tính năng **Custom Query** và đối tượng `custom` trong template Liquid.

---

## 🎯 Mục Đích & Nguyên Lý Hoạt Động

- **Mục đích**: Lấy các trường dữ liệu tùy chỉnh hoặc các trường ngoài mặc định của Shopify (như số PO, Metafields, chi tiết Discount, Product Category, v.v.) để hiển thị trên mẫu in / hóa đơn.
- **Biến `custom`**: Đại diện trực tiếp cho node chính được truy vấn trong GraphQL (`order` hoặc `draftOrder`).

> [!IMPORTANT]
> **Quy tắc Mapping Cú Pháp:**  
> Bỏ tên node gốc (`order` hoặc `draftOrder`) khi gọi trong Liquid, chỉ sử dụng tiền tố `custom.`.  
> - **Đúng**: `{{ custom.poNumber }}`  
> - **Sai**: `{{ custom.order.poNumber }}` hoặc `{{ custom.draftOrder.poNumber }}`

---

## 🔄 Vòng Đời Triển Khai (2 Bước Chính)

```mermaid
graph LR
    A[Bước 1: Khai báo GraphQL Query<br>tại tab Custom Query] --> B[Bước 2: Gọi biến custom.fieldName<br>tại tab Liquid Template]
```

### Bước 1: Khai Báo Query Trong Tab `Custom query`
Viết đoạn GraphQL query lấy chính xác các trường dữ liệu cần hiển thị.

Cấu trúc chuẩn của Query:
```graphql
query MyQuery($id: ID!) {
  order(id: $id) {
    id
    # Khai báo các trường cần lấy ở đây
  }
}
```
*(Nếu làm việc với đơn hàng nháp, thay `order(id: $id)` bằng `draftOrder(id: $id)`)*

---

### Bước 2: Sử Dụng Giá Trị Đã Truy Vấn Trong Tab `Liquid`
Sau khi khai báo các trường trong tab **Custom query**, bạn có thể gọi trực tiếp thông qua đối tượng `custom`.

> [!WARNING]
> Tất cả các trường được sử dụng trong Liquid **bắt buộc** phải được khai báo trước trong tab Custom Query. Nếu chưa khai báo, dữ liệu sẽ trả về rỗng (`blank`).

---

## 💡 Các Ví Dụ Thực Tế Phổ Biến

### Ví dụ 1: Hiển Thị Số Purchase Order (PO Number)

**1. Khai báo tại tab Custom query:**
```graphql
query MyQuery($id: ID!) {
  order(id: $id) {
    id
    poNumber
  }
}
```

**2. Sử dụng trong Liquid Template:**
```html
<p>Purchase order number: {{ custom.poNumber }}</p>
```

Hoặc kiểm tra điều kiện cài đặt hiển thị:
```liquid
{% if templateSettings.order_config.isShowPurchaseOrderNumber %}
  <p class="po-number">{{ label.poNumberText }}: {{ custom.poNumber }}</p>
{% endif %}
```

---

### Ví dụ 2: Hiển Thị Metafields Của Đơn Hàng (Order Metafields)

**1. Khai báo tại tab Custom query:**
```graphql
query MyQuery($id: ID!) {
  order(id: $id) {
    metafields(first: 25) {
      nodes {
        namespace
        key
        value
        type
      }
    }
  }
}
```

**2. Sử dụng trong Liquid Template:**
```liquid
{% for mf in custom.metafields.nodes %}
  {% assign mf_full_key = mf.namespace | append: '.' | append: mf.key %}
  <div class="metafield-item">
    <b>{{ mf.key }}:</b>
    <span>{{ mf.value }}</span>
  </div>
{% endfor %}
```

---

### Ví dụ 3: Hiển Thị Số Tiền Giảm Giá (Discount Amount)

**1. Khai báo tại tab Custom query:**
```graphql
query MyQuery($id: ID!) {
  order(id: $id) {
    discountApplications(first: 10) {
      nodes {
        value {
          ... on MoneyV2 {
            __typename
            amount
          }
        }
      }
    }
  }
}
```

**2. Sử dụng trong Liquid Template:**
```liquid
{% for discount in custom.discountApplications.nodes %}
  <p>Discount amount: {{ discount.value.amount }}</p>
{% endfor %}
```

---

### Ví dụ 4: Phân Nhóm Sản Phẩm Theo Danh Mục (Shopify Standard Category)

**1. Khai báo tại tab Custom query:**
```graphql
query MyQuery($id: ID!) {
  order(id: $id) {
    lineItems(first: 250) {
      nodes {
        product {
          category {
            name
          }
        }
      }
    }
  }
}
```

**2. Sử dụng trong Liquid Template:**
```liquid
{% for node in custom.lineItems.nodes %}
  <p>Category: {{ node.product.category.name }}</p>
{% endfor %}
```

---

## ⚡ Tóm Tắt Ghi Nhớ Nhanh

1. **Đối tượng `custom` là gì?**  
   Là đại diện trực tiếp cho node chính trong truy vấn (`order` hoặc `draftOrder`).  
   *Ví dụ: `{{ custom.poNumber }}`*

2. **Quy tắc bắt buộc:**  
   Bất kỳ field nào muốn dùng trong Liquid **phải được khai báo trước** trong tab Custom Query. Nếu muốn dùng `{{ custom.poNumber }}`, query bắt buộc phải chứa `poNumber`.

3. **Cú pháp bỏ node chính:**  
   Không viết `{{ custom.order.poNumber }}` hay `{{ custom.draftOrder.poNumber }}`. Luôn luôn dùng `{{ custom.poNumber }}`.
