# 📄 Hướng Dẫn Phát Triển & Tùy Chỉnh Shopify Liquid Templates

Chào mừng bạn đến với kho lưu trữ mã nguồn các mẫu tài liệu (Templates) tùy chỉnh cho các ứng dụng Shopify (như PDF Invoice, Order Printer, v.v.). Dự án này quản lý mã nguồn giao diện (HTML/CSS/Liquid) cùng cấu hình cài đặt (`schema.json`) cho từng mẫu hóa đơn, phiếu đóng gói, biên lai, và email.

Tài liệu này tổng hợp toàn bộ cấu trúc dự án, phân loại các dạng mẫu thiết kế, các trường hợp (cases) cần sửa code/adjust trên Liquid, và danh sách các câu hỏi thường gặp từ Merchant để giúp các nhà phát triển triển khai nhanh nhất.

---

## 📂 Cấu Trúc Thư Mục & Tổ Chức Dự Án

Thư mục gốc chứa các mẫu thiết kế riêng biệt và tài liệu hướng dẫn kỹ thuật nghiệp vụ:

```text
liquid/
├── [Tên-Mẫu-Thiết-Kế]/            # Thư mục cho từng template cụ thể (ví dụ: Elegant - Invoice, basic-receipt)
│   ├── [tên-file].liquid          # File template chính chứa code Liquid + HTML/CSS
│   └── schema.json                # File định nghĩa giao diện tùy chỉnh (UI Settings) trong app
├── cases-can-code.md              # Tài liệu các case KHÔNG THỂ sửa ở template (Cần dev Backend)
└── README.md                      # Hướng dẫn chung và tổng hợp các case sửa code (File này)
```

### Thành phần chính trong mỗi thư mục Template
1. **File `.liquid`**:
   - Chứa mã nguồn HTML, CSS, và các câu lệnh Liquid của Shopify để kéo dữ liệu động.
   - **Quy tắc quan trọng (CSS Scoping)**: Toàn bộ CSS trong thẻ `<style>` bắt buộc phải được giới hạn bằng ID của trang `#{{ pageId }}` (hoặc `#{{ documentId }}`) để tránh xung đột phong cách khi Merchant thực hiện in hàng loạt (Bulk Print).
2. **File `schema.json`**:
   - Định nghĩa các trường cấu hình trên giao diện tùy biến (Customize UI) của ứng dụng.
   - Cho phép Merchant bật/tắt các trường thông tin (ví dụ: show SKU, show Tax), thay đổi màu sắc, cỡ chữ, hoặc thêm nội dung tĩnh mà không cần biết viết code.

---

## 🎨 Phân Loại Các Dạng Template Trong Dự Án

Dự án hiện hỗ trợ các dạng biểu mẫu tài liệu chính sau:

1. **Hóa Đơn (Invoice)**:
   - *Ví dụ mẫu*: `Elegant - Invoice`, `corporate-template`, `customer-invoice`, `half-page-invoice` (cỡ A5), `v2-invoice`, `hardcode-english-template`.
   - *Đặc điểm*: Hiển thị đầy đủ thông tin giao dịch, sản phẩm, thuế, giảm giá, lịch sử thanh toán và số tiền cần thanh toán.
2. **Phiếu Đóng Gói (Packing Slip)**:
   - *Ví dụ mẫu*: `packing-slip-template`, `packing-slip-2.4`, `packing-slip-2.4-new`, `rocksolar-packing-slip`.
   - *Đặc điểm*: Dùng trong kho để đóng gói hàng hóa. Thường chỉ hiển thị thông tin sản phẩm, số lượng, mã SKU, khối lượng, vị trí lưu kho (location), không hiển thị giá tiền hay thông tin tài chính nhạy cảm.
3. **Biên Lai Bán Lẻ (Receipt)**:
   - *Ví dụ mẫu*: `basic-receipt`.
   - *Đặc điểm*: Thiết kế riêng cho máy in nhiệt (khổ giấy cuộn 80mm), tối giản thông tin, căn lề gọn gàng.
4. **Hóa Đơn Nháp (Draft Order)**:
   - *Ví dụ mẫu*: `draft-ỏder`.
   - *Đặc điểm*: Xuất hóa đơn tạm thời cho các đơn hàng nháp chưa thanh toán chính thức trên Shopify.
5. **Mẫu Email (Email Templates)**:
   - *Ví dụ mẫu*: `email`.
   - *Đặc điểm*: Các mẫu HTML gửi tự động hoặc thủ công cho khách hàng qua email (ví dụ: gửi hóa đơn PDF kèm theo).
6. **Mẫu Định Dạng Đặc Biệt**:
   - **Nhãn dán 4x6 (Label 4x6)**: `scenturion-4x6` (Tối ưu hóa kích thước cho giấy in mã vạch/vận đơn).
   - **Đa ngôn ngữ / Đọc từ phải sang trái (RTL)**: `arabic` (Hỗ trợ tiếng Ả Rập và bố cục đảo ngược).

---

## 🛠️ Các Case Sửa Code & Tùy Chỉnh Thường Gặp (Frontend/Liquid)

Dưới đây là tổng hợp các yêu cầu thay đổi phổ biến nhất từ khách hàng (Merchant) mà bạn có thể xử lý trực tiếp trên file `.liquid` và `schema.json`.

### 1. Thêm / Xóa / Điều Chỉnh Cột Trong Bảng Sản Phẩm
**Ngữ cảnh**: Merchant muốn thêm cột (như SKU, Weight, Barcode, Vendor) hoặc ẩn cột (như Price, Tax) trong bảng chi tiết mặt hàng.

**Cách thực hiện**:
- **Bước 1: Cập nhật biến đếm số cột (`column_count`)** ở đầu file Liquid. Biến này dùng để tính toán `colspan` cho các hàng tổng số ở chân bảng (Subtotal, Total, v.v.), tránh vỡ khung khi merchant bật/tắt các cột trong cài đặt.
  ```liquid
  {% assign column_count = 1 %} <!-- Cột Tên sản phẩm luôn hiển thị -->
  
  {% if templateSettings.product_config.isShowProductImage %}
    {% assign column_count = column_count | plus: 1 %}
  {% endif %}
  {% if templateSettings.product_config.isShowProductSKU %}
    {% assign column_count = column_count | plus: 1 %}
  {% endif %}
  {% if templateSettings.product_config.isShowProductPrice %}
    {% assign column_count = column_count | plus: 1 %}
  {% endif %}
  ```
- **Bước 2: Sửa tiêu đề bảng (`<thead>`)**:
  ```html
  <thead>
    <tr>
      <th>{{ 'product.name' | t }}</th>
      {% if templateSettings.product_config.isShowProductSKU %}
        <th>{{ 'product.sku' | t }}</th>
      {% endif %}
      ...
    </tr>
  </thead>
  ```
- **Bước 3: Sửa hàng nội dung (`<tbody>`)**:
  ```html
  {% for item in lineItems %}
    <tr>
      <td>{{ item.name }}</td>
      {% if templateSettings.product_config.isShowProductSKU %}
        <td>{{ item.sku }}</td>
      {% endif %}
      ...
    </tr>
  {% endfor %}
  ```
- **Bước 4: Áp dụng `colspan` động ở chân bảng (`<tfoot>` hoặc `<tbody>` phần tổng tiền)**:
  ```html
  <tr>
    <td colspan="{{ column_count | minus: 1 }}"><strong>Subtotal:</strong></td>
    <td>{{ total.subtotal.value }}</td>
  </tr>
  ```

---

### 2. Căn Chỉnh Chiều Rộng Cột Trong Bảng (Table Column Widths)
**Ngữ cảnh**: Cột tên sản phẩm quá dài làm đẩy lệch các cột số lượng và giá, hoặc bảng trông mất cân đối.

**Cách thực hiện**: Định nghĩa thuộc tính `width` rõ ràng bằng CSS hoặc Inline CSS cho từng cột (thường đặt ở thẻ `<th>` hoặc `<td>` đầu tiên):
```css
#{{ pageId }} .col-image { width: 10%; }
#{{ pageId }} .col-name  { width: 45%; }
#{{ pageId }} .col-sku   { width: 15%; }
#{{ pageId }} .col-qty   { width: 10%; }
#{{ pageId }} .col-total { width: 20%; }
```
*Lưu ý*: Tổng phần trăm chiều rộng của tất cả các cột hiển thị nên bằng `100%` để bảng trải đều hết chiều rộng trang.

---

### 3. Định Dạng Ngày Tháng và Tiền Tệ
**Ngữ cảnh**: Merchant muốn ngày hiển thị theo định dạng cụ thể (ví dụ: `DD/MM/YYYY`) hoặc hiển thị ký hiệu tiền tệ cụ thể.

**Cách thực hiện**:
- **Định dạng ngày tháng**: Sử dụng filter `date` của Liquid kết hợp với định dạng từ cài đặt.
  ```liquid
  <!-- Đọc định dạng từ cài đặt hoặc dùng mặc định -->
  {% assign settingDateTimeFormat = templateSettings.order_config.timeFormat | ms_liquid_date_format %}
  {% assign dateTimeFormat = settingDateTimeFormat | default: "%d/%m/%Y" %}
  
  <span>{{ order.createdAt | date: dateTimeFormat }}</span>
  ```
- **Định dạng tiền tệ**: Dùng filter định dạng tiền tệ chuyên biệt của ứng dụng (như `ms_format_currency`) để đảm bảo đồng nhất về chữ số thập phân và locale:
  ```liquid
  {{ total.grandTotal.valueNumber | ms_format_currency: currency: displayCurrencyCode, fractionDigits: fractionDigits, locale: locale }}
  ```

---

### 4. Xử Lý Số Tiền Chưa Thanh Toán (Balance Due / Amount Due)
**Ngữ cảnh**: Khách hàng muốn hóa đơn ghi rõ số tiền còn nợ (nếu đơn hàng mới thanh toán một phần hoặc mua nợ).

**Cách thực hiện**: Bạn có hai cách để lấy giá trị này:
- **Cách 1 (Khuyên dùng)**: Lấy trực tiếp từ dữ liệu tính toán sẵn của hệ thống.
  ```liquid
  {{ total.balance.value }}
  ```
- **Cách 2 (Tính thủ công)**: Nếu hệ thống chưa truyền sẵn giá trị balance định dạng chuỗi, bạn có thể tự tính từ số tiền gốc và số tiền đã thanh toán:
  ```liquid
  {% assign balanceAmount = total.grandTotal.valueNumber | minus: amountTransaction %}
  {{ balanceAmount | ms_format_currency: currency: displayCurrencyCode, fractionDigits: fractionDigits, locale: locale }}
  ```

---

### 5. Xử Lý Ảnh Đại Diện Sản Phẩm Bị Trống
**Ngữ cảnh**: Hóa đơn hiển thị ảnh sản phẩm, nhưng một số mặt hàng không có ảnh khiến khung ảnh bị vỡ hoặc hiện icon lỗi của trình duyệt.

**Cách thực hiện**: Kiểm tra sự tồn tại của ảnh sản phẩm và hiển thị một khối dự phòng (Placeholder) bằng SVG:
```html
<div class="product-image-container">
  {% if item.image != blank %}
    <img src="{{ item.image }}" alt="{{ item.name }}" class="product-img">
  {% else %}
    <!-- SVG Placeholder đại diện cho sản phẩm không ảnh -->
    <div class="product-img-placeholder">
      <svg viewBox="0 0 24 24" class="icon-box" style="width: 40px; height: 40px; color: #ccc;">
        <path fill="currentColor" d="M3,3V21H21V3H3M5,5H19V13L16,10L12,14L9,11L5,15V5M5,17.5L8.5,14L11,16.5L15,12.5L19,16.5V19H5V17.5Z"/>
      </svg>
    </div>
  {% endif %}
</div>
```

---

### 6. Thêm Cài Đặt Checkbox / Ô Nhập Liệu Mới Vào `schema.json`
**Ngữ cảnh**: Khách hàng muốn tự bật/tắt một khối thông tin nào đó (ví dụ: dòng chữ lưu ý ở chân trang) hoặc tự nhập một dòng text mà không cần nhờ Dev sửa code.

**Cách thực hiện**:
- **Bước 1: Khai báo trường mới trong `schema.json`**:
  ```json
  {
    "sections": [
      {
        "index": "footer_config",
        "label": "Cấu hình chân trang",
        "fields": [
          {
            "index": "isShowNote",
            "label": "Hiển thị ghi chú chân trang",
            "type": "checkbox",
            "default": true
          },
          {
            "index": "customFooterNote",
            "label": "Nội dung ghi chú",
            "type": "text",
            "default": "Cảm ơn quý khách đã mua sắm!"
          }
        ]
      }
    ]
  }
  ```
- **Bước 2: Sử dụng trong file `.liquid`**:
  ```html
  {% if templateSettings.footer_config.isShowNote %}
    <div class="footer-note">
      <p>{{ templateSettings.footer_config.customFooterNote }}</p>
    </div>
  {% endif %}
  ```

---

### 7. Lấy Dữ Liệu Bổ Sung Bằng Custom Query (Shopify Admin GraphQL)
*(Xem hướng dẫn chi tiết toàn tập tại [custom-query-readme.md](file:///c:/Users/BSS%20GROUP/Documents/liquid/custom-query-readme.md))*

**Ngữ cảnh**: Merchant muốn hiển thị các trường dữ liệu ngoài mặc định trên template (ví dụ: số Purchase Order (PO), Custom Metafields của đơn hàng, số tiền Discount cụ thể, Product Category...).

**Cơ chế hoạt động**:
Tính năng **Custom Query** cho phép bạn truy vấn thêm dữ liệu trực tiếp từ Shopify Admin GraphQL API và sử dụng ngay trong Liquid thông qua biến `custom`.
Quy trình thực hiện gồm 2 bước:

- **Bước 1: Khai báo query lấy dữ liệu (trong thẻ Custom query của App)**
  Bạn viết GraphQL query để lấy các trường cần thiết. `order` (hoặc `draftOrder`) sẽ là node chính và nó tương ứng trực tiếp với object `custom` trong Liquid.
  
  *Ví dụ lấy số PO và Metafields:*
  ```graphql
  query MyQuery($id: ID!) {
    order(id: $id) {
      id
      poNumber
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

- **Bước 2: Gọi dữ liệu trong Template (file `.liquid`)**
  Sau khi khai báo, bạn dùng tiền tố `custom.` để gọi dữ liệu. Lưu ý: **không** thêm chữ `order` vào giữa (ví dụ: sai `custom.order.poNumber`, đúng `custom.poNumber`).
  
  *Ví dụ hiển thị số PO:*
  ```html
  {% if custom.poNumber != blank %}
    <p>Purchase order number: {{ custom.poNumber }}</p>
  {% endif %}
  ```
  
  *Ví dụ lặp và hiển thị Metafields:*
  ```liquid
  {% for mf in custom.metafields.nodes %}
    <div>
      <b>{{ mf.key }}</b>: <span>{{ mf.value }}</span>
    </div>
  {% endfor %}
  ```

### 💡 Giải thích cơ chế Custom Query một cách siêu đơn giản

#### 1. Ẩn dụ thực tế: "Đi siêu thị"
- **Data mặc định**: Giống như bạn đi siêu thị mua những món cơ bản có sẵn trên kệ: *Tên khách hàng, Địa chỉ, Danh sách sản phẩm, Tổng tiền*.
- **Vấn đề**: Khách hàng yêu cầu phải in thêm **Số PO (Purchase Order)** hoặc **Thông tin giao dịch chi tiết** (các trường đặc biệt trong Shopify nhưng app mặc định không lấy về kệ).
- **Custom Query**: Giống như việc bạn nhờ nhân viên siêu thị *"vào kho lấy riêng cho tôi đúng hộp PO Number hoặc danh sách Transactions ra đây"*.

#### 2. Cú pháp mapping giữa GraphQL và Liquid:
Bỏ chữ `order` ở ngoài cùng, thêm `custom.` vào trước phần còn lại.

| GraphQL Query | Liquid Template | Ghi chú |
| :--- | :--- | :--- |
| `order { poNumber }` | `{{ custom.poNumber }}` | Trường đơn giản (Dạng Single value) |
| `order { transactions { id amountSet { shopMoney { amount } } } }` | `{{ custom.transactions[forloop.index0].amountSet.shopMoney.amount }}` | Trường phức tạp (Dạng danh sách/Array). Phải dùng index `forloop.index0` của vòng lặp chính để map đúng giao dịch. |

#### 3. Ví dụ thực tế 2: Hiển thị Lý do hủy đơn hàng (Cancel Reason)
- **Yêu cầu**: Hiển thị lý do hủy đơn hàng trực tiếp từ field của Order để khách hàng/nhân viên đối chiếu.
- **GraphQL Query**:
  ```graphql
  query MyQuery($id: ID!) {
    order(id: $id) {
      cancelReason
    }
  }
  ```
- **Liquid Template**:
  ```liquid
  <p>Lý do hủy đơn: {{ custom.cancelReason }}</p>
  ```

---

### 8. Xử Lý Hiển Thị Local Pickup (店頭受取)
**Ngữ cảnh**: Merchant muốn khi khách hàng chọn phương thức vận chuyển/nhận hàng là **Local Pickup** (Nhận hàng tại cửa hàng), trên biểu mẫu (như Biên lai, Hóa đơn) phần ngày gửi hàng **発送日：** (Shipping Date) sẽ hiển thị chữ **店頭受取** (Local Pickup) thay vì hiển thị ngày giao hàng hoặc trạng thái chuẩn bị hàng "発送準備中".

**Cách thực hiện**:
- **Bước 1**: Lấy thông tin tên phương thức vận chuyển từ `total.shipping.shippingRateName` hoặc `orderTotal.shipping.shippingRateName` và chuyển về dạng viết thường (lowercase).
- **Bước 2**: Kiểm tra xem tên phương thức vận chuyển có chứa các từ khóa liên quan đến Local Pickup như `pickup`, `pick up`, `店頭受取`, `店頭` hay không.
- **Bước 3**: Hiển thị giá trị tương ứng ở phần ngày gửi hàng/trạng thái.

*Ví dụ áp dụng trong file `.liquid`:*
```liquid
{%- assign is_local_pickup = false -%}
{%- assign shipping_rate_lower = "" -%}
{%- if total.shipping.shippingRateName != blank -%}
  {%- assign shipping_rate_lower = total.shipping.shippingRateName | downcase -%}
{%- elsif orderTotal.shipping.shippingRateName != blank -%}
  {%- assign shipping_rate_lower = orderTotal.shipping.shippingRateName | downcase -%}
{%- endif -%}

{%- if shipping_rate_lower contains 'pickup' or shipping_rate_lower contains 'pick up' or shipping_rate_lower contains '店頭受取' or shipping_rate_lower contains '店頭' -%}
  {%- assign is_local_pickup = true -%}
{%- endif -%}

<p>発送日：{% if is_local_pickup %}店頭受取{% elsif shipping_date %}{{ shipping_date }}{% else %}発送準備中{% endif %}</p>
```

---

### 9. Phân Nhóm Sản Phẩm Theo Danh Mục (Category Grouping) — Dùng Custom Query
**Ngữ cảnh**: Merchant muốn phân nhóm sản phẩm trên hóa đơn theo **Shopify Standard Product Category** (ví dụ: Electronic Cigarettes, Fruit Flavored Drinks, Cleaning Products...) thay vì hiển thị danh sách chung.

> **⚠️ Lưu ý quan trọng**: Trường **Category** trong Shopify Admin (Shopify Standard Product Taxonomy) KHÔNG được app truyền sẵn vào template dưới dạng `item.productType` hay `item.category`. Cần sử dụng **Custom Query** (GraphQL) để lấy dữ liệu này.

**Bước 1: Thêm Custom Query trong app** (tab Custom query):
```graphql
query MyQuery($id: ID!) {
  order(id: $id) {
    id
    lineItems(first: 250) {
      nodes {
        product {
          productType
          category {
            name
          }
          productCategory {
            productTaxonomyNode {
              name
            }
          }
        }
      }
    }
  }
}
```
*(Query lấy cả 3 trường: `category.name`, `productCategory.productTaxonomyNode.name`, và `productType` để đảm bảo tương thích với mọi API version)*

**Bước 2: Code Liquid trong template** (tab Liquid):
```liquid
<tbody>
  {% comment %} === Category Grouping via Custom Query === {% endcomment %}
  {% assign has_custom_categories = false %}
  {% assign categories_str = "" %}
  {% for node in custom.lineItems.nodes %}
    {% assign cat_val = node.product.category.name
      | default: node.product.productCategory.productTaxonomyNode.name
      | default: node.product.productType %}
    {% if cat_val != blank %}
      {% assign has_custom_categories = true %}
      {% unless categories_str contains cat_val %}
        {% if categories_str != "" %}
          {% assign categories_str = categories_str | append: "|||" %}
        {% endif %}
        {% assign categories_str = categories_str | append: cat_val %}
      {% endunless %}
    {% endif %}
  {% endfor %}
  {% assign categories = categories_str | split: "|||" %}

  {% if has_custom_categories and categories.size > 0 %}
    {% for current_category in categories %}
      <tr class="category-header-row">
        <td colspan="{{ column_count }}" style="background-color: ...; padding: 8px 12px; font-weight: bold; text-transform: uppercase;">
          <p class="section-title" style="margin: 0; font-size: 14px;">{{ current_category }}</p>
        </td>
      </tr>

      {% for item in lineItems %}
        {% assign node = custom.lineItems.nodes[forloop.index0] %}
        {% assign itemCat = node.product.category.name
          | default: node.product.productCategory.productTaxonomyNode.name
          | default: node.product.productType | default: "General" %}
        {% if itemCat == current_category %}
          <tr class="line-item-row">
            <!-- Hiển thị thông tin dòng sản phẩm -->
          </tr>
        {% endif %}
      {% endfor %}
    {% endfor %}
  {% else %}
    {% comment %} Fallback: Không có Custom Query → hiển thị bình thường không nhóm {% endcomment %}
    {% for item in lineItems %}
      <tr class="line-item-row">
        <!-- Hiển thị thông tin dòng sản phẩm -->
      </tr>
    {% endfor %}
  {% endif %}
</tbody>
```

**Cơ chế ưu tiên trường dữ liệu:**
| Thứ tự | Trường | Ghi chú |
|---|---|---|
| 1 | `node.product.category.name` | Shopify Standard Category (API 2024-01+) |
| 2 | `node.product.productCategory.productTaxonomyNode.name` | API version cũ hơn |
| 3 | `node.product.productType` | Product Type (free-text, fallback cuối) |

*(Xem thêm hướng dẫn Custom Query chi tiết tại [custom-query-readme.md](custom-query-readme.md))*

---

### 10. Xử Lý Khối Tổng Chiết Khấu / Giảm Giá (Total Discount Summary)
**Ngữ cảnh**: Chiết khấu hiển thị đúng cho từng dòng sản phẩm nhưng phần tổng chiết khấu (Total Discount) lại bị ẩn hoặc không xuất hiện ở phần tóm tắt (summary section) ở chân hóa đơn.

**Cách thực hiện**:
- **Nguyên nhân**: Cấu hình `isShowDiscount` bị tắt hoặc biến `discountValue` bị rỗng khi dữ liệu chiết khấu nằm ở cấu trúc object khác (`total.discount.value` / `orderTotal.discount.value`).
- **Giải pháp**: Bổ sung các biến dự phòng (fallback variables) và mở rộng điều kiện hiển thị ở khối tổng quan:
  ```liquid
  {% assign totalDiscountValue = discountValue | default: total.discount.value | default: orderTotal.discount.value %}
  {% assign discountDetailsList = orderDiscountDetails | default: total.discount.details | default: orderTotal.discount.details %}
  {% if isShowDiscount or totalDiscountValue != blank or discountDetailsList.size > 0 %}
    {% if totalDiscountValue != blank or discountDetailsList.size > 0 %}
      <div class="total-discount">
        <div class="total-line">
          <span class="summary-title">{{ discountTextLabel | default: 'Discount' }}</span>
          <span class="total-value">{{ totalDiscountValue }}</span>
        </div>
        {% if isShowDiscountDetail or isShowDiscountDetail == nil %}
          {% if discountDetailsList.size > 0 %}
            <div class="discount-detail">
              {% for discountDetail in discountDetailsList %}
                <div class="total-line">
                  <span class="summary-indent">{{ discountDetail.label }}</span>
                  <span class="total-value">{{ discountDetail.value }}</span>
                </div>
              {% endfor %}
            </div>
          {% endif %}
        {% endif %}
      </div>
    {% endif %}
  {% endif %}
  ```

---

### 11. Xử Lý Đơn Hàng Pick Up / Click & Collect Bị Mặc Định Về Địa Chỉ Head Office
**Ngữ cảnh**: Đơn hàng Click & Collect (lấy tại cửa hàng) khi vừa tạo trên Shopify (chưa bấm "Ready for collection") bị hiển thị sai tên/địa chỉ lấy hàng thành "Head Office" (Trụ sở chính), chỉ khi nhân viên bấm sẵn sàng lấy hàng thì mới hiển thị đúng chi nhánh khách chọn (ví dụ: Bentleigh hay Malvern).

**Cách thực hiện**:
- **Nguyên nhân**: Shopify tự động cập nhật `shippingCompany` / `shippingAddress` thành địa chỉ mặc định của cửa hàng khi đơn vừa tạo. Nếu code Liquid chỉ đọc `item.fulfillmentLocation` hoặc `shippingCompany` thì sẽ bị mặc định về "Head Office".
- **Giải pháp**: Ưu tiên đọc tên phương thức vận chuyển khách chọn lúc checkout (`total.shipping.shippingRateName`), kiểm tra từ khóa chi nhánh (như `Bentleigh`, `Malvern`, `Headoffice`) trước để xác định chính xác địa điểm lấy hàng ngay khi đơn vừa khởi tạo.
  ```liquid
  {% assign shippingRateNameLower = total.shipping.shippingRateName | downcase | strip %}
  {% assign shippingCompanyLower = shippingCompany | downcase | strip %}

  {% assign pickupLocationName = '' %}
  {% if shippingRateNameLower contains 'bentleigh' %}
    {% assign pickupLocationName = 'Bentleigh' %}
  {% elsif shippingRateNameLower contains 'malvern' %}
    {% assign pickupLocationName = 'Malvern' %}
  {% elsif shippingRateNameLower contains 'headoffice' or shippingRateNameLower contains 'head office' %}
    {% assign pickupLocationName = 'Headoffice' %}
  {% endif %}
  ```

---

### 12. Xử Lý Ẩn Giá So Sánh (Compare-at Price) Khi Bằng $0.00 Hoặc Không Có Giảm Giá
**Ngữ cảnh**: Cột giá đơn vị hiển thị giá so sánh bị gạch ngang số tiền `$0.00` (`~~$0.00~~ $99.95`) trông không thẩm mỹ khi sản phẩm không được giảm giá hoặc giá so sánh không được nhập.

**Cách thực hiện**:
- **Nguyên nhân**: Code cũ chỉ kiểm tra bật/tắt cấu hình `isShowProductCompareAtPrice` mà không lọc các giá trị bằng 0 (`$0.00`, `$0`, rỗng) hoặc không so sánh `compareAtPrice` với `unitPrice`.
- **Giải pháp**: Loại bỏ ký tự tiền tệ/dấu phẩy, ép kiểu sang dạng số (`plus: 0`) và chỉ hiển thị khi `comparePriceNum > 0` và `comparePriceNum > unitPriceNum`:
  ```liquid
  {% if isShowProductCompareAtPrice and item.compareAtPrice != blank %}
    {% assign comparePriceClean = item.compareAtPrice | replace: '$', '' | replace: ',', '' | replace: ' ', '' | strip %}
    {% assign comparePriceNum = comparePriceClean | plus: 0 %}
    {% assign unitPriceClean = itemUnitPrice | replace: '$', '' | replace: ',', '' | replace: ' ', '' | strip %}
    {% assign unitPriceNum = unitPriceClean | plus: 0 %}
    {% if comparePriceNum > 0 and comparePriceNum > unitPriceNum %}
      <p class="unit-price-value strikethrough">{{ item.compareAtPrice }}</p>
    {% endif %}
  {% endif %}
  ```

---

### 13. Hiển Thị Phí Vận Chuyển (Shipping Fee) Phía Dưới Thuế (Tax) & Đảm Bảo Luôn Hiển Thị Khi Có Phí
**Ngữ cảnh**: Merchant muốn di chuyển vị trí hiển thị dòng Phí vận chuyển (Shipping Fee) nằm phía dưới phần Thuế (Tax) và ngay phía trên Grand Total (thay vì nằm trên Tax), đồng thời giải quyết trường hợp đơn hàng có phí vận chuyển nhưng không hiển thị trên hóa đơn/biên lai.

**Cách thực hiện**:
- **Di chuyển khối lệnh Liquid trong Bảng tổng số (Totals Table)**: Di chuyển đoạn code render Shipping Fee (`isShowShipping`) từ vị trí phía trên Tax xuống nằm ngay sau khối Thuế (`isShowTaxVatGst`) và trước `grandTotal`.
- **Cập nhật điều kiện hiển thị linh hoạt**: Khi cài đặt cấu hình `templateSettings.grand_total_config.isShowShipping` chưa được bật (`false`), Liquid sẽ ẩn dòng Shipping Fee. Để dòng Shipping Fee tự động hiển thị mỗi khi đơn hàng có phí vận chuyển, bổ sung kiểm tra sự tồn tại của `total.shipping.value`:
  ```liquid
  {% if templateSettings.grand_total_config.isShowShipping or total.shipping.value %}
    <tr class="{{ total.shipping.code }}-label-row {{ templateSettings.template_static_config.colorSettings.totalLabelRow }}">
      <td class="col-4 {{ templateSettings.template_static_config.colorSettings.totalLabelRow }}" colspan="2">
        <p class="text-start total-label {{ total.shipping.code }}-label {{ templateSettings.template_static_config.colorSettings.totalLabel }}">
          <span>{{ label.shippingText }}</span>
          {% if templateSettings.grand_total_config.isShowShippingRateName %}
            <span class="label-additional">{{ total.shipping.shippingRateName }}</span>
          {% endif %}
        </p>
      </td>
      <td class="col-4 {{ templateSettings.template_static_config.colorSettings.totalLabelRow }}">
        <div class="text-right-value-container">
          <p class="text-end total-value {{ total.shipping.code }}-value {{ templateSettings.template_static_config.colorSettings.totalValue }}">
            {{ total.shipping.value }}
          </p>
        </div>
      </td>
    </tr>
  {% endif %}
  ```

---

## ❓ Các Câu Hỏi & Yêu Cầu Thường Gặp Từ Merchant

Dưới đây là cẩm nang các câu hỏi/yêu cầu Merchant thường đề xuất và hướng xử lý nhanh:

| Merchant Hỏi gì? | Có sửa được bằng code Liquid không? | Giải quyết thế nào? |
|---|---|---|
| *"Tôi muốn thay đổi font chữ sang font Poppins của Google"* | **CÓ** | Thêm `@import` hoặc `<link>` tải font Poppins ở phần đầu file Liquid, và cấu hình font-family trong CSS scoped. |
| *"Tôi muốn thêm cột hiển thị tên Hãng sản xuất (Vendor)"* | **CÓ** | Dùng biến `{{ item.vendor }}` để render ra cột mới trong bảng sản phẩm. |
| *"Tôi muốn ẩn hoàn toàn giá tiền vì đây là Phiếu đóng gói (Packing Slip)"* | **CÓ** | Xóa hoặc ẩn các cột Price, Total, và phần Footer chứa tổng tiền trong template. |
| *"Số tiền giảm giá ở từng sản phẩm thì hiển thị nhưng tổng số tiền giảm giá ở cuối hóa đơn lại không thấy"* | **CÓ** | Bổ sung biến fallback `totalDiscountValue` và mở rộng điều kiện kiểm tra ở phần summary. Xem [Mục 10](#10-xử-lý-khối-tổng-chiết-khấu--giảm-giá-total-discount-summary). |
| *"Đơn Click & Collect chưa xử lý xong cứ bị hiển thị nhầm địa chỉ Head Office thay vì chi nhánh khách chọn"* | **CÓ** | Ưu tiên đọc từ tên phương thức vận chuyển `total.shipping.shippingRateName` để lấy chi nhánh ngay từ lúc tạo đơn. Xem [Mục 11](#11-xử-lý-đơn-hàng-pick-up--click--collect-bị-mặc-định-về-địa-chỉ-head-office). |
| *"Giá gạch ngang (Compare-at Price) bị hiển thị ~~$0.00~~ khi sản phẩm không giảm giá"* | **CÓ** | Chuyển chuỗi giá về dạng số và chỉ hiển thị khi `compareAtPrice > 0` và lớn hơn `unitPrice`. Xem [Mục 12](#12-xử-lý-ẩn-giá-so-sánh-compare-at-price-khi-bằng-000-hoặc-không-có-giảm-giá). |
| *"Tôi muốn chuyển Phí vận chuyển (Shipping Fee) xuống dưới Thuế (Tax) và hiển thị tự động khi có phí"* | **CÓ** | Di chuyển khối `isShowShipping` xuống dưới `isShowTaxVatGst` và mở rộng điều kiện `{% if templateSettings.grand_total_config.isShowShipping or total.shipping.value %}`. Xem [Mục 13](#13-hiển-thị-phí-vận-chuyển-shipping-fee-phía-dưới-thuế-tax--đảm-bảo-luôn-hiển-thị-khi-có-phí). |
| *"Tôi muốn phân nhóm sản phẩm theo từng danh mục (Thuốc riêng, Vệ sinh riêng)"* | **CÓ** (Cần Custom Query) | Dùng Custom Query lấy `product.category.name` từ GraphQL, sau đó nhóm items trong Liquid. Xem [Mục 9](#9-phân-nhóm-sản-phẩm-theo-danh-mục-category-grouping--dùng-custom-query). |
| *"Tôi muốn hiển thị hình ảnh barcode (mã vạch) của đơn hàng"* | **CÓ** | Dùng bộ sinh mã vạch có sẵn của hệ thống: `{{ order.name | ms_barcode }}`. |
| *"Tôi muốn số hóa đơn tự tăng độc lập (INV-001, INV-002...)"* | **KHÔNG** (Cần Backend) | Template không lưu trữ trạng thái. Tham khảo [cases-can-code.md#c2](file:///c:/Users/BSS%20GROUP/Documents/liquid/cases-can-code.md#c2). Workaround: Dùng mã đơn Shopify `INV-{{ order.name }}`. |
| *"Tôi muốn tự động gửi email đính kèm hóa đơn PDF khi khách thanh toán"* | **KHÔNG** (Cần Backend) | Cần tích hợp webhook và email service bên thứ ba. Tham khảo [cases-can-code.md#c1](file:///c:/Users/BSS%20GROUP/Documents/liquid/cases-can-code.md#c1). |
| *"Tôi muốn hiển thị VAT Number thu thập được từ Metafield của khách hàng"* | **KHÔNG** (Nếu metafield chưa được app fetch) | Cần Backend fetch metafield đó trước. Tham khảo [cases-can-code.md#a1](file:///c:/Users/BSS%20GROUP/Documents/liquid/cases-can-code.md#a1). |

---

## ⚡ Quy Trình Làm Việc Theo Mô Hình Agile/Scrum & Vai Trò Hybrid

Dự án được vận hành và tối ưu hóa theo mô hình Sprint Agile, thúc đẩy sự kết hợp giữa kỹ thuật (Developer) và quản lý sản phẩm (BA/PO/PM):

### 1. Vòng Đời Xử Lý Yêu Cầu (Requirements Lifecycle)

```mermaid
graph TD
    A[Yêu cầu từ Merchant/Khách hàng] --> B(BA/PO Phân Tích Nghiệp Vụ)
    B --> C{Sửa được ở Template?}
    C -- Có (HTML/CSS/Liquid) --> D[Liquid Developer triển khai]
    C -- Không (Thiếu Data/Logic Backend) --> E[Chuyển Task cho Backend Dev]
    D --> F[Kiểm Thử & Nghiệm Thu trong Sprint]
    E --> F
    F --> G[Bàn giao cho Merchant]
```

### 2. Chi Tiết Từng Vai Trò Trong Dự Án

* **Business Analyst (BA) / Product Owner (PO):**
  - **Nhận yêu cầu:** Phân tích nhu cầu hiển thị tài liệu của Merchant.
  - **Thẩm định tính khả thi:** Đối chiếu với tài liệu [cases-can-code.md](file:///c:/Users/BSS%20GROUP/Documents/liquid/cases-can-code.md) và mục [Các Case Sửa Code Thường Gặp](#các-case-sửa-code--tùy-chỉnh-thường-gặp-frontendliquid) để xác định yêu cầu có sửa được trực tiếp trên Liquid hay phải cần đội ngũ Backend lập trình thêm API/GraphQL để fetch dữ liệu.
  - **Quản lý Backlog & Viết User Story:** Mô tả rõ mục tiêu, giao diện mong muốn và tiêu chí nghiệm thu (Acceptance Criteria) cho tính năng mới.
* **Liquid Developer (Kỹ thuật):**
  - **Triển khai giao diện:** Viết code Liquid/HTML/CSS tối ưu, đáp ứng các tiêu chuẩn hiển thị chéo trình duyệt và xuất file PDF sắc nét.
  - **Cấu hình tùy biến:** Thiết lập các cấu trúc cài đặt trực quan trong `schema.json` để Merchant tự cấu hình dễ dàng.
* **Project Manager (PM):**
  - **Lập kế hoạch Sprint:** Đảm bảo tiến độ hoàn thành các mẫu tùy chỉnh đúng hạn.
  - **Kiểm soát rủi ro:** Theo dõi các tính năng phức tạp cần sự phối hợp giữa Frontend Liquid và Backend App API để tránh trễ Sprint.

---

## 📘 Tài Liệu Quan Trọng Cần Lưu Ý

Trước khi bắt tay vào triển khai bất kỳ yêu cầu tùy chỉnh (customization request) nào, bắt buộc phải tham khảo tài liệu:
* **[Tài liệu Cases Can Code](file:///c:/Users/BSS%20GROUP/Documents/liquid/cases-can-code.md):** Tổng hợp chi tiết danh sách các yêu cầu **không thể giải quyết chỉ bằng Liquid/CSS** (ví dụ: Metafields chưa được fetch, lịch sử giao dịch Transaction History, tồn kho Inventory Level, quy đổi tiền tệ thực tế,...). Tài liệu này cung cấp sẵn lý do kỹ thuật và các giải pháp khắc phục tạm thời (workaround) để bạn tư vấn trực tiếp cho khách hàng.
