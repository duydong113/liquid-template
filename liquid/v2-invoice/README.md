# V2-Invoice Templates - Ghi chú chỉnh sửa

---

## 📄 mobelstone.liquid — Thêm Footer công ty

### Mô tả thay đổi
Thêm phần **footer thông tin công ty** vào cuối invoice, hiển thị thông tin doanh nghiệp chia làm 3 cột theo bố cục ngang.

### Nội dung footer

| Cột trái (Địa chỉ) | Cột giữa (Liên hệ) | Cột phải (Ngân hàng) |
|---------------------|---------------------|----------------------|
| **Moebel-Store24** | www.moebel-store24.de | Ust.ID.: DE 300205784 |
| Inh. Muharrem Kaya | info@moebel-store24.de | Sparkasse Herford |
| Scheidkamp 10 | Tel.: 05732 9991938 | BIC: WLAHDE44XXX |
| 32584 Löhne | Fax: 05732 9991939 | IBAN: DE86494501200180610818 |

### Vị trí chỉnh sửa

#### 1. CSS — Thêm styles cho footer (dòng ~725-742)

```css
#{{ pageId }} .company-footer {
  display: flex;
  justify-content: space-between;
  border-top: 1px solid var(--color3, #ccc);
  padding-top: 16px;
  margin-top: 30px;
}

#{{ pageId }} .company-footer .footer-col {
  flex: 1;
}

#{{ pageId }} .company-footer .footer-col p {
  font-size: 10px !important;
  line-height: 160% !important;
  font-weight: 400 !important;
  margin: 0 !important;
}
```

**Đặt tại:** Cuối block `<style>` thứ 2, sau selector `.header-title-column`, trước thẻ đóng `</style>`.

#### 2. HTML — Thêm block footer (dòng ~2288-2309)

```html
<!-- Company Footer -->
<div class="company-footer">
  <div class="footer-col">
    <p><strong>Moebel-Store24</strong></p>
    <p>Inh. Muharrem Kaya</p>
    <p>Scheidkamp 10</p>
    <p>32584 Löhne</p>
  </div>
  <div class="footer-col" style="text-align: center;">
    <p>www.moebel-store24.de</p>
    <p>info@moebel-store24.de</p>
    <p>Tel.: 05732 9991938</p>
    <p>Fax: 05732 9991939</p>
  </div>
  <div class="footer-col" style="text-align: right;">
    <p>Ust.ID.: DE 300205784</p>
    <p>Sparkasse Herford</p>
    <p>BIC: WLAHDE44XXX</p>
    <p>IBAN: DE86494501200180610818</p>
  </div>
</div>
```

**Đặt tại:** Sau phần trademark (`label.createByMagestore`), trước thẻ đóng `</div>` của container chính.

### Ghi chú kỹ thuật
- Footer dùng **flexbox** chia 3 cột đều nhau (`flex: 1`).
- Có đường kẻ trên (`border-top`) để ngăn cách với nội dung phía trên.
- Font size nhỏ hơn nội dung chính (10px) để phù hợp với thiết kế footer.
- Nội dung hiện tại là **hardcode** — nếu muốn thay đổi thông tin, cần sửa trực tiếp trong HTML.

### Ngày sửa
📅 2026-07-20

---

## 📄 Klassikweltshop.liquid — Tự động lấy Ngày giao / Vận chuyển (Lieferdatum)

### Mô tả thay đổi
Tự động lấy ngày vận chuyển / giao hàng (`fulfillment date`) từ hệ thống Shopify/Liquid và hiển thị lên invoice dưới dạng **`Lieferdatum`** bên dưới dòng `Rechnungsdatum`.

### Vị trí chỉnh sửa
Tại phần hiển thị tổng quan đơn hàng (Order Overview), khu vực hiển thị thông tin ngày tháng đơn hàng.

### Code đính kèm

```liquid
{% assign raw_fulfillment_date = nil %}
{% if custom.fulfillments and custom.fulfillments.size > 0 %}
  {% for f in custom.fulfillments %}
    {% assign f_date = f.createdAt | default: f.created_at | default: f.updatedAt | default: f.updated_at %}
    {% if f_date != blank %}
      {% assign raw_fulfillment_date = f_date %}
      {% break %}
    {% endif %}
  {% endfor %}
{% endif %}
{% if raw_fulfillment_date == blank and fulfillments and fulfillments.size > 0 %}
  {% for f in fulfillments %}
    {% assign f_date = f.createdAt | default: f.created_at | default: f.updatedAt | default: f.updated_at %}
    {% if f_date != blank %}
      {% assign raw_fulfillment_date = f_date %}
      {% break %}
    {% endif %}
  {% endfor %}
{% endif %}
{% if raw_fulfillment_date == blank and order.fulfillments and order.fulfillments.size > 0 %}
  {% for f in order.fulfillments %}
    {% assign f_date = f.createdAt | default: f.created_at | default: f.updatedAt | default: f.updated_at %}
    {% if f_date != blank %}
      {% assign raw_fulfillment_date = f_date %}
      {% break %}
    {% endif %}
  {% endfor %}
{% endif %}
{% if raw_fulfillment_date == blank %}
  {% assign raw_fulfillment_date = order.fulfillmentDate | default: order.fulfillment_date | default: order.fulfilledAt | default: order.fulfilled_at %}
{% endif %}

{% if templateSettings.order_config.isShowOrderDate %}
  <p class="order-date-format">Rechnungsdatum: {{ order.orderDate | date: dateTimeFormat, reversedTimezoneOffsetMinutes }}</p>
{% endif %}
{% if raw_fulfillment_date != blank %}
  <p class="delivery-date-format">Lieferdatum: {{ raw_fulfillment_date | date: dateTimeFormat, reversedTimezoneOffsetMinutes }}</p>
{% endif %}
```

### Ghi chú kỹ thuật
- Tự động fallback duyệt lần lượt các nguồn đối tượng fulfillment: `custom.fulfillments` -> `fulfillments` -> `order.fulfillments` -> `order.fulfilledAt` / `order.fulfillmentDate`.
- Định dạng ngày tháng sử dụng filter `date: dateTimeFormat, reversedTimezoneOffsetMinutes` đồng nhất với định dạng cài đặt thời gian hệ thống của template.

### Ngày sửa
📅 2026-08-03

---

## 📄 orphic.liquid — Chỉnh sửa hiển thị Type sản phẩm, xóa cột HS Code & thêm Waybill Number

### Mô tả thay đổi
1. **Items Column**: Đổi tên sản phẩm hiển thị ở cột Items từ `item.name` thành **Product Type** (e.g. `Stainless Steel Mechanical Watch`).
2. **Cột HS Code**: Xóa bỏ cột HS Code (bao gồm `<th>` ở header và `<td>` ở body table).
3. **Waybill Number**: Thêm thông tin Waybill Number bên dưới phần **Payment Information**, chỉ hiển thị khi có dữ liệu tracking (`Shopify tracking number`).

### Vị trí chỉnh sửa

#### 1. Xử lý dữ liệu Waybill Number & cập nhật điều kiện hiển thị Payment Column
**Đặt tại:** Ngay trước phần tính toán layout Overview / Shipping / Payment.

```liquid
{% assign waybill_list = "" %}
{% if trackingInfo and trackingInfo.size > 0 %}
  {% for track in trackingInfo %}
    {% assign track_str = "" %}
    {% if track.company and track.company != "" %}
      {% assign track_str = track.company %}
    {% endif %}
    {% if track.number and track.number != "" %}
      {% if track_str != "" %}
        {% assign track_str = track_str | append: " - " %}
      {% endif %}
      {% assign track_str = track_str | append: track.number %}
    {% endif %}
    {% if track_str != "" %}
      {% unless waybill_list contains track_str %}
        {% if waybill_list != "" %}
          {% assign waybill_list = waybill_list | append: ", " %}
        {% endif %}
        {% assign waybill_list = waybill_list | append: track_str %}
      {% endunless %}
    {% endif %}
  {% endfor %}
{% endif %}

{% if waybill_list == blank %}
  {% assign fulfillment_list = custom.fulfillments | default: fulfillments | default: order.fulfillments %}
  {% if fulfillment_list and fulfillment_list.size > 0 %}
    {% for f in fulfillment_list %}
      {% assign f_company = f.tracking_company | default: f.trackingCompany | default: f.company %}
      {% assign f_number = f.tracking_number | default: f.trackingNumber | default: f.number %}
      {% assign track_str = "" %}
      {% if f_company and f_company != "" %}
        {% assign track_str = f_company %}
      {% endif %}
      {% if f_number and f_number != "" %}
        {% if track_str != "" %}
          {% assign track_str = track_str | append: " - " %}
        {% endif %}
        {% assign track_str = track_str | append: f_number %}
      {% endif %}
      {% if track_str != "" %}
        {% unless waybill_list contains track_str %}
          {% if waybill_list != "" %}
            {% assign waybill_list = waybill_list | append: ", " %}
          {% endif %}
          {% assign waybill_list = waybill_list | append: track_str %}
        {% endunless %}
      {% endif %}
    {% endfor %}
  {% endif %}
{% endif %}

{% if waybill_list == blank %}
  {% assign direct_number = order.trackingNumber | default: order.tracking_number | default: trackingNumber %}
  {% assign direct_company = order.trackingCompany | default: order.tracking_company | default: trackingCompany %}
  {% if direct_number and direct_number != "" %}
    {% if direct_company and direct_company != "" %}
      {% assign waybill_list = direct_company | append: " - " | append: direct_number %}
    {% else %}
      {% assign waybill_list = direct_number %}
    {% endif %}
  {% endif %}
{% endif %}

{% assign isShowPayment = templateSettings.payment_config.isShowPaymentAddress
  or templateSettings.payment_config.isShowPaymentMethod
  or templateSettings.payment_config.isShowCard
  or (waybill_list and waybill_list != "")
%}
```

#### 2. Hiển thị Waybill Number bên dưới Payment Information
**Đặt tại:** Trong thẻ `<div class="column-container">` của `isShowPayment`, phía dưới thông tin card type.

```html
{% if waybill_list and waybill_list != "" %}
  <div class="waybill-info-container mt-3">
    <h3 class="{{ templateSettings.template_static_config.colorSettings.sectionTitle }} section-title waybill-title">Waybill Number</h3>
    <p class="waybill-value">{{ waybill_list }}</p>
  </div>
{% endif %}
```

#### 3. Xóa cột HS Code trong bảng sản phẩm
- Xóa thẻ `<th>` tiêu đề HS Code ở `<thead>`.
- Xóa thẻ `<td>` chứa giá trị hardcode `91022100` ở `<tbody>`.

#### 4. Hiển thị Type sản phẩm ở cột Items
**Đặt tại:** Trong vòng lặp `{% for item in lineItems %}`.

```liquid
{% assign custom_node = custom.lineItems.nodes[forloop.index0] %}
{% assign item_type = custom_node.product.productType
  | default: custom_node.product.type
  | default: item.productType
  | default: item.product_type
  | default: item.type
  | default: item.product.productType
  | default: item.product.type
  | default: item.name %}

<p class="text-start product-name-value {{ templateSettings.template_static_config.colorSettings.productNameValue }}">{{ item_type }}</p>
```

### Ghi chú kỹ thuật
- `item_type` lấy ưu tiên từ Product Type / Product Taxonomy Node, nếu không có sẽ tự động fallback về `item.name`.
- `waybill_list` thu thập tracking company và tracking number từ nhiều nguồn fallback (`trackingInfo`, `fulfillments`, `order.fulfillments`, `order.trackingNumber`) để đảm bảo luôn lấy được dữ liệu nếu storefront/app đã fetch.

### Ngày sửa
📅 2026-08-06

---

## 📄 taxid.liquid — Hiển thị Customer VAT Number dưới Bill To (Payment Information)

### Mô tả thay đổi
Sử dụng tính năng **Custom Query** để lấy `customer.taxSettings.taxId` từ Shopify Admin GraphQL API ([TaxSettings](https://shopify.dev/docs/api/admin-graphql/latest/objects/TaxSettings)), kết hợp fallback `customer.taxNumber` (biến có sẵn của app) để hiển thị **VAT number** dưới phần **Bill To / Payment Information**.

### 1. Cấu hình tại tab `Custom query`
Dán câu truy vấn GraphQL sau vào tab **Custom query** trong app editor:

```graphql
query MyQuery($id: ID!) {
  order(id: $id) {
    id
    customer {
      taxSettings {
        taxId
      }
    }
  }
}
```

### 2. Sử dụng trong tab `Liquid` ([taxid.liquid](file:///home/jay/Downloads/liquid-20260723T082053Z-1-001/liquid/v2-invoice/taxid.liquid))

**Đặt tại:** Trong thẻ `<div class="column-container">` của `isShowPayment`, sau phần `isShowCard` (dòng ~1284).

```liquid
{% assign customerVatNumber = custom.customer.taxSettings.taxId | default: customer.taxNumber %}
{% if customerVatNumber != blank %}
  <p class="vat-number-label">VAT number: {{ customerVatNumber }}</p>
{% endif %}
```

**Mapping theo custom-query-readme.md:**
- GraphQL: `order → customer → taxSettings → taxId`
- Liquid: bỏ node gốc `order` → `custom.customer.taxSettings.taxId`
- Fallback: `customer.taxNumber` (biến có sẵn của app)

### Ngày sửa
📅 2026-08-17
