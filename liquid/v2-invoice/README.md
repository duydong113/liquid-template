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

---

## 📄 edx.liquid — Hiển thị Invoice Date từ Fulfillment Confirmed Date (không dùng Metafield)

### Mô tả thay đổi
Tự động lấy ngày hoàn thành/vận chuyển đơn hàng (`fulfillment confirmed date` / `fulfillment.createdAt` / `order.fulfilledAt`) và hiển thị dưới dạng **`Invoice Date`** ngay bên dưới dòng `Order Date`.

### Vị trí chỉnh sửa
Tại phần **Order Overview** (`<div class="col-{{ 12 | divided_by: numberColumn }} ... column-container">`), ngay dưới thẻ hiển thị `Order Date`.

### Code đã thêm

```liquid
{% assign raw_fulfillment_date = nil %}
{% if custom.fulfillments.nodes and custom.fulfillments.nodes.size > 0 %}
  {% for f in custom.fulfillments.nodes %}
    {% assign f_date = f.createdAt | default: f.created_at | default: f.updatedAt | default: f.updated_at %}
    {% if f_date != blank %}
      {% assign raw_fulfillment_date = f_date %}
      {% break %}
    {% endif %}
  {% endfor %}
{% elsif custom.fulfillments and custom.fulfillments.size > 0 %}
  {% for f in custom.fulfillments %}
    {% assign f_date = f.createdAt | default: f.created_at | default: f.updatedAt | default: f.updated_at %}
    {% if f_date != blank %}
      {% assign raw_fulfillment_date = f_date %}
      {% break %}
    {% endif %}
  {% endfor %}
{% endif %}
{% if raw_fulfillment_date == blank and fulfillments.nodes and fulfillments.nodes.size > 0 %}
  {% for f in fulfillments.nodes %}
    {% assign f_date = f.createdAt | default: f.created_at | default: f.updatedAt | default: f.updated_at %}
    {% if f_date != blank %}
      {% assign raw_fulfillment_date = f_date %}
      {% break %}
    {% endif %}
  {% endfor %}
{% elsif raw_fulfillment_date == blank and fulfillments and fulfillments.size > 0 %}
  {% for f in fulfillments %}
    {% assign f_date = f.createdAt | default: f.created_at | default: f.updatedAt | default: f.updated_at %}
    {% if f_date != blank %}
      {% assign raw_fulfillment_date = f_date %}
      {% break %}
    {% endif %}
  {% endfor %}
{% endif %}
{% if raw_fulfillment_date == blank and order.fulfillments.nodes and order.fulfillments.nodes.size > 0 %}
  {% for f in order.fulfillments.nodes %}
    {% assign f_date = f.createdAt | default: f.created_at | default: f.updatedAt | default: f.updated_at %}
    {% if f_date != blank %}
      {% assign raw_fulfillment_date = f_date %}
      {% break %}
    {% endif %}
  {% endfor %}
{% elsif raw_fulfillment_date == blank and order.fulfillments and order.fulfillments.size > 0 %}
  {% for f in order.fulfillments %}
    {% assign f_date = f.createdAt | default: f.created_at | default: f.updatedAt | default: f.updated_at %}
    {% if f_date != blank %}
      {% assign raw_fulfillment_date = f_date %}
      {% break %}
    {% endif %}
  {% endfor %}
{% endif %}
{% if raw_fulfillment_date == blank and order.successfulFulfillments %}
  {% assign sf_list = order.successfulFulfillments.nodes | default: order.successfulFulfillments %}
  {% for f in sf_list %}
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
  <p class="order-date-format">
    {{ label.orderDateText }}: {{ order.orderDate | date: dateTimeFormat, reversedTimezoneOffsetMinutes }}
  </p>
{% endif %}
{% if raw_fulfillment_date != blank or templateSettings.order_config.isShowFulfillBy %}
  <p class="invoice-date-format">
    Invoice Date: {{ raw_fulfillment_date | default: order.fulfillBy | default: order.orderDate | date: dateTimeFormat, reversedTimezoneOffsetMinutes }}
  </p>
{% endif %}
```

### Ngày sửa
📅 2026-09-04

---

## 📄 industryuniforms.liquid — Custom Tax Invoice (Industry Uniforms)

### Mô tả thiết kế
Tạo mẫu hóa đơn tùy chỉnh theo đúng thiết kế của khách hàng Industry Uniforms:
- **Header**: Logo thương hiệu "Industry Uniforms" góc trái kèm tiêu đề "Tax Invoice" màu xanh thép `#356585` góc phải.
- **Thanh thông tin doanh nghiệp (Business Meta Bar)**: Giới hạn bởi 2 đường kẻ ngang viền 2px (`#356585`), chia 3 cột:
  - Cột 1: ABN (`83 630 883 288`), slogan (`THE UNIFORM, PRINT & EMBROIDERY SPECIALISTS`), email liên hệ.
  - Cột 2: PO Box (`PO BOX 159,Earlwood NSW 2206`), số điện thoại (`Tel: 1300 955 779`).
  - Cột 3: Ngày (`Date: 21/9/26`), số hóa đơn (`Invoice #: 3280`), mã khách hàng (`Customer ID: Tactical Concrete`).
- **Địa chỉ (To & Ship to)**: Cột bên trái hiển thị tên/công ty khách hàng kèm số điện thoại liên hệ (`Contact - 0466 242 533`), cột bên phải hiển thị địa chỉ giao hàng (`Ship to: 75 Chittering St Muchea WA 6501`).
- **Bảng chi tiết mặt hàng (Line Items Table)**:
  - Gồm 6 cột: `Item #`, `Description`, `Sizes`, `Qty`, `Unit Price`, `Line Total`.
  - Header nền màu xanh đậm `#356585`, chữ trắng in đậm, khoảng cách giữa các cột được tách rời bởi đường viền trắng (`border-spacing: 2px 2px`).
  - Dòng xen kẽ (Zebra striping): Dòng chẵn có nền màu xanh nhạt `#dce6ee`, dòng lẻ nền trắng.
  - Hỗ trợ hiển thị kích thước tự động từ properties/variant option (`Sizes`), màu sắc và SKU.
- **Tổng tiền (Totals Section)**:
  - Căn lề phải bên dưới bảng: `Subtotal`, `GST`, và `Amount (Incl GST)`.
  - Ô giá trị tổng `Amount (Incl GST)` được đóng khung khối màu xanh nhạt `#dce6ee` với chữ in đậm nổi bật.
- **Thông tin thanh toán ngân hàng (Bank Details)**: Căn giữa ở nửa dưới trang:
  - `INDUSTRY UNIFORMS Pty Ltd`
  - `BSB: 062-159   A/C 1031 7371`
- **Footer**:
  - Bên trái: `SYDNEY | MELBOURNE | BRISBANE | PERTH | ADELAIDE`
  - Bên phải: `www.industryuniforms.com.au`

### File tạo mới
- [industryuniforms.liquid](file:///home/jay/Downloads/liquid-20260723T082053Z-1-001/liquid/v2-invoice/industryuniforms.liquid)
- [industryuniforms.liquid](file:///home/jay/Downloads/liquid-20260723T082053Z-1-001/liquid/newday/industryuniforms.liquid)

### Ngày tạo
📅 2026-09-24

---

## 📄 alhua.liquid — Hiển thị VAT Number dưới Company Name trong Payment Information

### Mô tả thay đổi
Sử dụng tính năng **Custom Query** kết hợp fallback Metafields / TaxSettings để hiển thị **VAT Number** ngay bên dưới tên công ty (`company-label`) trong phần **Informacje o płatności** (Payment Information), theo yêu cầu của khách hàng (order WA2701).

### 1. Cấu hình tại tab `Custom query`
Dán câu truy vấn GraphQL sau vào tab **Custom query** trong app:

```graphql
query MyQuery($id: ID!) {
  order(id: $id) {
    id
    customer {
      taxSettings {
        taxId
      }
      metafields(first: 50) {
        nodes {
          namespace
          key
          value
        }
      }
    }
  }
}
```

### 2. Sử dụng trong Liquid ([alhua.liquid](file:///home/jay/Downloads/liquid-20260723T082053Z-1-001/liquid/v2-invoice/alhua.liquid))
Đặt trong khối `isShowPayment` và `isShowPaymentAddress`, ngay dưới `<p class="company-label">{{ paymentInfo.company }}</p>`:

```liquid
<p class="company-label">{{ paymentInfo.company }}</p>
{% if customerVatNumber != blank %}
  {% assign vat_clean = customerVatNumber | strip %}
  {% assign vat_lower = vat_clean | downcase %}
  <p class="vat-number-label">
    {%- if vat_lower contains 'vat number' or vat_lower contains 'vat_number' -%}
      {{ vat_clean }}
    {%- elsif vat_lower contains 'vat:' or vat_lower contains 'nip:' -%}
      VAT Number: {{ vat_clean | remove_first: 'VAT:' | remove_first: 'vat:' | remove_first: 'NIP:' | remove_first: 'nip:' | strip }}
    {%- else -%}
      VAT Number: {{ vat_clean }}
    {%- endif -%}
  </p>
{% endif %}
<p class="address-label">{{ paymentInfo.address }}</p>
```

### Ngày sửa
📅 2026-10-12

---

## 📄 tribal-handicraft.liquid — Thêm trường Invoice Date tự động lấy ngày Fulfillment

### Mô tả thay đổi
- Thêm trường **Invoice Date** hiển thị ngay dưới **Order Date** trong khu vực Order Overview.
- **Khi đơn hàng chưa fulfill (unfulfilled)**: Trường `Invoice Date:` để trống giá trị (không hiện ngày) để kế toán không kê khai thuế sớm tránh rủi ro đơn bị hủy.
- **Khi đơn hàng đã fulfill**: Tự động lấy ngày fulfillment (`createdAt` của fulfillment hoặc `order.fulfilledAt` / `order.fulfillmentDate`) và format chuẩn theo cài đặt ngày giờ của template.

### Cập nhật 📅 2026-10-22
- Khi đơn hàng chưa có ngày fulfillment hoặc đơn chưa fulfill, tự động fallback về ngày hiện tại (`'now'` - Today's date) thay vì trùng lặp lại ngày đặt hàng (`order.orderDate`), đúng theo yêu cầu của khách hàng về ngày xuất hóa đơn.

---

## 📄 powertwitter.liquid — Hiển thị Payment Provider (Zahlung mit) ở Order Overview

### Mô tả thay đổi
- Hiển thị tên cổng thanh toán (**Payment Provider** / **Payment Method**, ví dụ: `PayPal Express Checkout`) ngay bên dưới dòng ngày đặt hàng (**Bestelldatum** / `orderDateTextLabel`) ở cột bên phải khu vực Order Overview theo yêu cầu của khách hàng.
- Tiêu đề nhãn: **`Zahlung mit: `**.
- Lấy linh hoạt theo thứ tự ưu tiên từ: `transaction.gateway_display_name` -> `formattedGateway` -> `gateway` -> `paymentInfo.paymentMethodName` -> `paymentInfo.paymentMethod` -> `order.payment_gateway_names` -> `order.gateway`.

### Vị trí chỉnh sửa
Tại khối `<div class="order-detail">` -> `<div class="info-block">`, ngay dưới phần `isShowOrderDate`.

### Ngày sửa
📅 2026-10-14

---

## 📄 yousa.liquid — Tính toán và hiển thị giảm giá từ Compare-at Price kết hợp Shopify Discount

### Mô tả thay đổi
- Khách hàng yêu cầu hiển thị khoản chênh lệch giữa **Compare-at Price** và **Price** (`compare at price - price`) vào cột **Discount** của từng dòng sản phẩm (Line Items).
- Bảo toàn và cộng dồn với giảm giá cài đặt trực tiếp trong Shopify (dedicated discount / coupon codes, `item.discount` / `item.discounts`) mà không làm mất hoặc ghi đè giảm giá này (`without disturbing the discount coming from dedicated discount setting`).
- Hỗ trợ đầy đủ định dạng tiền tệ (ký hiệu trước/sau, phân cách thập phân `.` hoặc `,`, phân cách hàng nghìn) và hiển thị tag giảm giá khi bật cài đặt hiển thị tag.

### Vị trí chỉnh sửa
Tại khối hiển thị cột Discount của dòng sản phẩm: `{% if templateSettings.product_config.isShowProductDiscount %}` trong bảng danh sách sản phẩm.

### Ngày sửa
📅 2026-10-16

### Cập nhật 📅 2026-11-04 (Khách yêu cầu chuyển từ narrow margin sang standard margin - Invoice ID: 40)
- **Vấn đề phản hồi**:
  - Khách hàng (Ali Jan - Yousha Elia) phản hồi hóa đơn ID 40 hiện có lề hẹp (narrow margin: 24px ~ 0.25in), nội dung hiển thị quá sát mép giấy. Yêu cầu chuyển sang lề tiêu chuẩn (standard margin).
- **Giải pháp xử lý**:
  - **Chuẩn hóa lề trang (Page Margins)**: Đổi `padding: 24px;` thành `padding: 0.5in;` cho `#{{ pageId }}.preview-container` để áp dụng lề chuẩn an toàn 0.5 inch (1/2" ~ 12.7mm) đều 4 phía, giúp bố cục thông thoáng, chuyên nghiệp và an toàn trên mọi máy in mà không làm vỡ các cột bảng chi tiết sản phẩm.
  - **Tối ưu in ấn**: Khai báo `@page { size: auto; margin: 0; }` trong `@media print` để loại bỏ lề mặc định của trình duyệt/PDF exporter, đảm bảo lề in thực tế khớp 100% với giao diện preview.

### Cập nhật 📅 2026-11-05 (Sửa lỗi khối Footer & Totals bị tràn sang trang 2 khi in)
- **Vấn đề phản hồi**:
  - Sau khi tăng lề trang, khi khách hàng bấm in/Save as PDF từ trình duyệt Chrome, khối Footer (Opmerkingen / Bedankt voor je aankoop) và bảng Tổng tiền (Totals) bị đẩy sang trang thứ 2, trong khi trang 1 còn rất nhiều khoảng trống.
- **Nguyên nhân kỹ thuật**:
  - CSS in ấn cũ khai báo `min-height: 297mm !important;` (bằng 100% chiều cao khổ A4) kèm flexbox `margin-top: auto !important;` trên `.footer-and-total-container`.
  - Khi in qua Chrome với lề in mặc định hoặc giới hạn vùng in vật lý của máy in, chiều cao khả dụng của trang 1 nhỏ hơn 297mm. Flexbox đẩy khối footer xuống đáy chạm mốc 297mm khiến trình duyệt ngắt trang và đẩy toàn bộ khối footer sang trang 2.
- **Giải pháp xử lý**:
  - Trong `@media print`: Xóa bỏ `min-height: 297mm !important;` và chuyển `#{{ pageId }}.preview-container` về `display: block !important; min-height: auto !important; height: auto !important;`.
  - Thiết lập lại `margin-top: 24px !important;` cho `#{{ pageId }} .footer-and-total-container` trong `@media print` để khối footer và totals nối tiếp tự nhiên ngay sau bảng chi tiết sản phẩm, đảm bảo toàn bộ hóa đơn gói gọn trọn vẹn trong 1 trang duy nhất khi in.

---

## 📄 militelo.liquid — Căn chỉnh vị trí 2 địa chỉ cho phong bì Size 9 Double Window Envelope & Xóa chữ "Customer"

### Mô tả thay đổi
- Khách hàng (Militello Farm Supply) sử dụng loại phong bì **Size 9 Double Window Envelope** tiêu chuẩn của Mỹ (2 cửa sổ nhìn thấy địa chỉ người gửi và người nhận khi gập 3 hóa đơn).
- **Căn chỉnh địa chỉ người gửi (Store Address / Our Address)**: Bắt đầu chính xác ở vị trí **3/4" (0.75 in)** từ mép trên cùng của trang giấy (`padding-top: 0.75in;`). Thay đổi `align-items: flex-start` ở header row để địa chỉ cửa hàng không bị đẩy xuống đáy ngang hàng với chữ "INVOICE".
- **Căn chỉnh địa chỉ khách hàng (Customer Address)**: Bắt đầu chính xác ở vị trí **2 1/2" (2.5 in)** từ mép trên cùng của trang giấy (`min-height: 2.5in; margin-bottom: 0;` ở header container, padding-top của vùng nội dung là 0).
- **Xóa nhãn "Customer"**: Bỏ thẻ `<span>{{- label.customerSectionText -}}</span>` theo yêu cầu của khách hàng, căn lề trái thẳng hàng với khối địa chỉ người gửi.
- **Tối ưu in ấn (@media print)**: Khai báo `@page { size: letter; margin: 0; }` để khi in hoặc xuất PDF chuẩn khổ Letter (US), vị trí lề vật lý khớp 100% với cửa sổ phong bì Size 9.

### Vị trí chỉnh sửa
1. **CSS `@media print`**: Thêm `@page { size: letter; margin: 0; }`.
2. **CSS Store Info**: Thêm `margin-top: 0 !important;` cho `.store-info-section`.
3. **CSS Header & Left Column**: Chuyển `.wrap-columns-header` sang `align-items: flex-start; padding: 0px 24px 0px 0px;`, đặt `.left-column-container` có `padding-top: 0.75in;`, `.right-column-container` có `padding-top: 24px;`, `.section-header-container` có `min-height: 2.5in; margin-bottom: 0;`.
4. **CSS & HTML Customer Container**: Đổi layout `.customer-container` thành `flex-direction: column; align-items: flex-start;` và xóa nhãn `label.customerSectionText`.

### Ngày sửa
📅 2026-10-19

### Cập nhật 📅 2026-10-21 (Khách feedback sau khi in thử trên phong bì thực tế)
- **Vấn đề phản hồi**:
  1. Hai ô địa chỉ khi gập vào phong bì vẫn bị lệch xuống dưới (khách chụp ảnh phong bì và yêu cầu dịch cả 2 ô lên trên thêm 1/4 inch - "Shift them both up another 1/4 inch", đo đạc thực tế: top window 3/4", khoảng cách giữa 2 ô 1 1/4").
  2. Lề hai bên (side margins) bị cắt chữ khi in thực tế bằng máy in (chữ mép trái như "Thank you" bị mất "Th", bảng sản phẩm sát viền giấy do lề 24px ~ 0.25in nhỏ hơn unprintable area của máy in).
- **Giải pháp xử lý**:
  1. **Dịch 2 ô địa chỉ lên 1/4" (0.25 in)**:
     - Khối địa chỉ cửa hàng (Top window / Return Address): bắt đầu ở vị trí `0.5in` (1/2") từ mép trên.
     - Khối địa chỉ khách hàng (Bottom window / Customer Address): bắt đầu ở vị trí `2.25in` (2 1/4") từ mép trên (`0.5in` padding + `1.75in` min-height).
  2. **Chuẩn hóa lề trang (Page Margins) chống cắt chữ và không bị sát tờ giấy**:
     - Thiết lập trực tiếp `padding: 0.5in;` lên `#{{ pageId }}.preview-container` để toàn bộ trang có lề an toàn 0.5 inch (1/2") đều cả 4 phía (trên, dưới, trái, phải).
     - Reset các padding con bên trong (`.exclude-header-container`, `.left-column-container`, `.wrap-columns-header`) về 0 để tránh cộng dồn padding hoặc vỡ layout.
     - Đảm bảo an toàn 100% không bị cắt chữ trên mọi máy in, giao diện preview cách đều mép giấy đẹp mắt và vẫn khớp chính xác khung cửa sổ phong bì Size 9.

### Cập nhật 📅 2026-10-22 (Khách feedback căn lề khối địa chỉ khách hàng / Bottom Window)
- **Vấn đề phản hồi**:
  - Khách gửi ảnh phong bì thực tế: Ô địa chỉ người gửi (Top window) và lề trang (0.5in) đã hoàn hảo ("The page margins are perfect").
  - Ô địa chỉ khách hàng (Bottom window) ở loại phong bì này nằm lùi sâu vào trong so với ô trên, khiến phần đầu địa chỉ người nhận (tên khách hàng, số nhà, tên thành phố) bị che khuất dưới mép phong bì bên trái (chỉ nhìn thấy phần đuôi "...l Tunstall", "... Pope Hill Road", "...tville 14062").
  - Khách yêu cầu: *"The customer address needs to be indented to at least 1.25 inches."*
- **Giải pháp xử lý**:
  - Thêm `padding-left: 1.25in;` cho `#{{ pageId }} .customer-container` trong [militelo.liquid](file:///home/jay/Downloads/liquid-20260723T082053Z-1-001/liquid/v2-invoice/militelo.liquid).
  - Giữ nguyên `padding: 0.5in;` chuẩn của trang và đường viền phân cách `border-bottom` trải đều toàn chiều rộng, chỉ dịch chuyển khối nội dung địa chỉ khách hàng sang phải 1.25 inch để hiển thị trọn vẹn và an toàn bên trong cửa sổ dưới của phong bì.


---

## 📄 acanour.liquid — Hiển thị Product Metafield COSMOS ngay sau tên sản phẩm (Template ID: 31)

### Mô tả thay đổi
- Khách hàng (Arganour) yêu cầu hiển thị giá trị metafield **COSMOS** (`custom.cosmos_para_factura`) ngay sau tên sản phẩm (**Product Title / Name**) trên hóa đơn, thay vì hiển thị như một dòng thông tin bổ sung riêng biệt ở phía dưới.
- Hiển thị inline ngay sau `itemName` theo định dạng `{{ itemName }} - {{ cosmosMetafield }}` (tự động xử lý nếu giá trị đã có sẵn dấu gạch nối, ngoặc đơn hoặc ký tự ngăn cách).
- Hỗ trợ lấy dữ liệu linh hoạt từ `item.dataMetafields`, fallback sang `item.product.metafields.custom.cosmos_para_factura`, `item.metafields`, thuộc tính sản phẩm và GraphQL custom query nếu có.
- Tránh trùng lặp hiển thị: Tự động bỏ qua (`continue`) trường `cosmos_para_factura` trong vòng lặp hiển thị metafields mặc định phía dưới nếu khách hàng đang bật cài đặt hiển thị product metafields.

### Vị trí chỉnh sửa
Tại khối lặp các dòng sản phẩm `{% for item in lineItems %}` trong [acanour.liquid](file:///home/jay/Downloads/liquid-20260723T082053Z-1-001/liquid/v2-invoice/acanour.liquid).

### Ngày sửa
📅 2026-10-21

---

## 📄 orange.liquid — Tự động lấy HS/HSN Code & Country of Origin từ Shopify Variant qua Custom Query & Sửa lỗi Compare-at Price NaN

### Mô tả vấn đề & yêu cầu khách hàng (Boarding Pass / Indian GST Invoice)
- Khách hàng thắc mắc tại sao đã nhập HS/HSN Code và Country of Origin ở trường hải quan mặc định của Variant trong Shopify Admin nhưng trên hóa đơn regular invoice thì `{{ item.hsCode }}` và `{{ item.countryRegion }}` đều bị rỗng (blank).
- Khách không muốn phải tạo và quản lý thủ công Metafields riêng cho từng sản phẩm.
- Ngoài ra trên hóa đơn thực tế của khách xuất hiện nhãn `HS Code:` rỗng không có giá trị, và cột `Compare-at price` bị hiển thị lỗi `₹NaN`.

### Nguyên nhân kỹ thuật
1. **Dữ liệu mặc định**: Biến `item.hsCode` và `item.countryRegion` chỉ được app tự động nạp ở các mẫu đặc thù (Commercial Invoice / Packing Slip), các mẫu Regular Invoice không query sẵn node `InventoryItem` của Shopify để tối ưu hiệu năng.
2. **Template bị lỗi thẻ HTML**: Có thẻ mở `<p class="text-start">` chưa đóng và dòng gán `item.variant.harmonized_system_code` không tồn tại trong Liquid context mặc định.
3. **Compare-at price**: Khi sản phẩm không có compare-at price, giá trị trả về bị lỗi format parse ra chuỗi `₹NaN`.

### Giải pháp xử lý
1. **GraphQL Custom Query**:
   Dán câu query sau vào tab **Custom query** trong app:
   ```graphql
   query MyQuery($id: ID!) {
     order(id: $id) {
       id
       lineItems(first: 250) {
         nodes {
           id
           variant {
             id
             inventoryItem {
               harmonizedSystemCode
               countryCodeOfOrigin
             }
           }
         }
       }
     }
   }
   ```
2. **Liquid Template ([orange.liquid](file:///home/jay/Downloads/liquid-20260723T082053Z-1-001/liquid/v2-invoice/orange.liquid))**:
   - Trong vòng lặp `{% for item in lineItems %}`: lấy dữ liệu từ `custom.lineItems.nodes[forloop.index0].variant.inventoryItem` với fallback về `item.hsCode` / `item.countryRegion`.
   - Chỉ in `HSN Code` và `Country of Origin` khi có dữ liệu (tránh in nhãn trống `HS Code:` khi không có giá trị).
   - Xóa bỏ đoạn thẻ `<p>` lỗi và tránh in trùng lặp 2 dòng HSN Code.
   - Bổ sung điều kiện kiểm tra `compareAtPriceClean contains 'NaN' == false`, hiển thị dấu `-` nếu không có giá so sánh để tránh hiển thị `₹NaN`.

### Ngày sửa
📅 2026-10-27

---

## 📄 dairho.liquid — Khắc phục lỗi định dạng tiền tệ (M541.00 / Importe 0.00) & Hiển thị Total Discount khi khác 0

### Mô tả vấn đề & yêu cầu khách hàng (DAIRHO / Cotización)
1. **Lỗi Currency Symbol & Format**:
   - Khi in hóa đơn/cotización, Grand Total hiển thị dạng `M541.00` (ký tự `M` thay vì `$`), và các số bị mất định dạng (`incomplete numbers`).
   - Yêu cầu hiển thị chuẩn định dạng số nguyên có dấu phẩy hàng nghìn, có ký hiệu `$` phía trước và hậu tố `MXN` phía sau: ví dụ `123000` -> `$123,000 MXN`.
2. **Lỗi Importe dòng sản phẩm hiển thị 0.00**:
   - Khi số lượng sản phẩm là 15, cột `Importe` (Row Total) bị trả về `0.00` thay vì thành tiền.
3. **Hiển thị Total Discount**:
   - Khách yêu cầu: hiển thị dòng giảm giá tổng (`Total discount`) nếu giá trị khác `0` ("Además, requiero que aparezca el descuento total si es diferente a '0'").

### Nguyên nhân kỹ thuật
1. **Nhận diện quốc gia Mexico**:
   - Template cũ gán `isMexico = false` mặc định và chỉ kiểm tra `shippingAddress.address contains 'Mexico'`. Với các đơn báo giá (Cotización), khách không nhập địa chỉ chứa chữ "Mexico" dẫn đến `isMexico = false`.
   - Khi đó, code lấy ký tự đầu tiên của `order.total` (`"MX$541.00"` -> `slice: 0, 1` = `"M"`) làm `currencySymbol`.
   - Grand Total in ra `{{ currencySymbol | replace: 'MX$', '$' }}` -> vì là `"M"` nên không replace được `'MX$'`, in ra `M541.00`.
2. **Lỗi Importe 0.00**:
   - Trong bảng dòng sản phẩm, code sử dụng `item.rowTotal | remove: currencySymbol`.
   - Với `currencySymbol = "M"`, chuỗi `"MX$466.00"` bị xóa `"M"` còn `"X$466.00"`.
   - Sau khi xóa `$`, chuỗi còn `"X466.00"`. Bộ lọc tiếp theo chỉ tìm xóa `'MX'` chứ không xóa `'X'` đứng đầu.
   - Khi Liquid thực hiện `"X466.00" | plus: 0`, chuỗi bắt đầu bằng chữ cái không thể parse số và trả về `0` -> dẫn đến `Importe` hiển thị `0.00`.
3. **Total Discount**:
   - Dòng discount trước đây bị bọc trong điều kiện `{% if templateSettings.grand_total_config.isShowDiscount %}`. Nếu app update hoặc merchant chưa tích bật thiết lập này, dòng discount sẽ bị ẩn dù đơn hàng có giảm giá.

### Giải pháp xử lý
1. **Chuẩn hóa nhận diện Mexico & Tiền tệ**:
   - Mặc định gán `isMexico = true` (Dairho là doanh nghiệp Mexico tại CDMX) trừ khi đơn rõ ràng là ngoại tệ khác `MXN`.
   - Gán chuẩn `currencySymbol = '$'` và `currencySuffix = ' MXN'`.
   - Bỏ việc cắt chuỗi `slice: 0, 1` tránh lấy nhầm ký tự `M` từ tiền tố `MX$`.
2. **Xử lý chuỗi giá an toàn**:
   - Làm sạch toàn bộ các tiền tố tiền tệ `'MX$'`, `'MXN'`, `'MX'`, `'US$'`, `'USD'`, `'US'`, `'$'` trước khi parse số bằng `| plus: 0 | floor`, ngăn chặn triệt để lỗi sinh ra chuỗi `"X..."` gây ra giá trị 0.
   - Grand Total hiển thị chuẩn định dạng `$123,000 MXN` (hoặc format `ms_format_currency` không số thập phân `fractionDigits: 0` kèm dấu phẩy ngăn cách hàng nghìn).
3. **Hiển thị Total Discount linh hoạt**:
   - Tính toán `computedDiscountTotal` và `rawDiscountValue` độc lập; tự động hiển thị dòng giảm giá khi discount khác 0 (`rawDiscountValue > 0 or computedDiscountTotal > 0`) hoặc khi cài đặt `isShowDiscount` được bật, và chỉ ẩn khi giá trị giảm giá bằng 0.

### Ngày sửa
📅 2026-10-29

---

## 📄 no85.liquid & no85.json — Tách biệt cài đặt Logo Header/Footer, đổi font Customer Name sang Poppins, hiển thị Order Notes trước Footer

### Mô tả yêu cầu
1. **Font chữ**:
   - Customer name (tên khách hàng ở Shipping Address & Payment/Billing Info) hiển thị font `Poppins`.
   - Các tiêu đề (heading family: store name, order number, section title, table headers, paid status, thank you note) áp dụng font `'Lato', 'Albert Sans', sans-serif`.
2. **Tách biệt Logo Header và Logo Footer**:
   - Trước đây setting logo footer bị ăn chung theo `templateSettings.heading_config` (`templateLogo`), khiến thay đổi logo ở header thì footer cũng đổi theo.
   - Bổ sung cấu hình riêng biệt cho Footer Logo trong [no85.json](file:///home/jay/Downloads/liquid-20260723T082053Z-1-001/liquid/v2-invoice/no85.json) (`isShowFooterLogo`, `footerLogoUrl`, `footerLogoSize` nằm trong `other_config` -> `subSection.footer`).
   - Cập nhật [no85.liquid](file:///home/jay/Downloads/liquid-20260723T082053Z-1-001/liquid/v2-invoice/no85.liquid) để Header Logo chỉ nhận từ `heading_config` và Footer Logo chỉ nhận từ setting footer riêng biệt (hoặc `custom_image` của barcode).
3. **Vị trí Order Notes**:
   - Di chuyển khối Order Notes từ cuối chân trang (dưới cùng sau thông tin cửa hàng) lên phía trước footer (đặt ở khu vực bên trái bảng Totals, phía trên đường kẻ ngang phân cách trước thông điệp "Thank you for your purchase!").

### Ngày sửa
📅 2026-11-02

---

## 📄 thecctvstore.liquid — Mẫu Hóa đơn Custom cho The CCTV Store (TCS Security UK)

### Mô tả thiết kế
Tạo mẫu hóa đơn tùy chỉnh theo đúng bản mẫu của **The CCTV Store** ([thecctvstore.co.uk](https://thecctvstore.co.uk)):
1. **Header**:
   - Bên trái: Logo thương hiệu (Fallback vector emblem badge "HELPING YOU KEEP AN EYE" màu đỏ + tên thương hiệu `the cctv store.co.uk`, hoặc logo từ cấu hình template).
   - Bên phải: Thông tin cửa hàng (Tên cửa hàng, địa chỉ Limbrick, Blackburn, số điện thoại `0333 3399 549`, email `info@thecctvstore.co.uk`, VAT Number `GB518921967`).
2. **Thông tin địa chỉ & Hóa đơn**:
   - Cột 1: `INVOICE TO` (Công ty, tên khách hàng, địa chỉ, thành phố, bưu chính, quốc gia).
   - Cột 2: `SHIP TO` (Thông tin giao hàng tương ứng).
   - Cột 3: Mã QR liên kết đơn hàng + Tiêu đề `INVOICE`, số hóa đơn (ví dụ: `# TCSUK-W2154`) và ngày hóa đơn định dạng chữ.
3. **Bảng sản phẩm (Line Items Table)**:
   - Header bảng màu đen tuyền (`#000000`), chữ trắng in hoa: `PRODUCT`, `PRICE`, `QTY`, `VAT`, `TOTAL`.
   - Các hàng xen kẽ nền: hàng lẻ nền xám xanh nhạt (`#edf2f7`), hàng chẵn nền trắng (`#ffffff`).
   - Cột sản phẩm gồm thumbnail vuông có viền gọn gàng, tên sản phẩm và các thuộc tính/variant (`Choose Capacity`, `Colour`, v.v.).
   - Cột `PRICE`: Đơn giá chưa thuế (`unitPriceExcludeTax`).
   - Cột `QTY`: Số lượng căn giữa.
   - Cột `VAT`: Tiền thuế của dòng sản phẩm (`taxAmount`).
   - Cột `TOTAL`: Thành tiền chưa thuế (`priceExcludeTax` / `rowTotalExcludeTax`).
4. **Phần Thanh toán & Tổng tiền**:
   - Bên trái: Thông tin `PAYMENT` (phương thức thanh toán) và `SHIPPING` (gói vận chuyển).
   - Bên phải: Bảng chi tiết tổng tiền:
     - `Subtotal` (Tổng tiền hàng chưa thuế)
     - `Shipping` (Phí vận chuyển)
     - `Total excl. VAT` (Tổng tiền trước thuế)
     - `VAT 20%` (Tiền thuế VAT)
     - Khối `Total incl. VAT`: Nổi bật với nền đen tuyền (`#000000`), chữ trắng đậm.
5. **Chân trang (Footer)**:
   - Đường kẻ ngang ngăn cách.
   - Lời cảm ơn in hoa đậm: `THANK YOU FOR YOUR BUSINESS`.
   - Dòng pháp lý công ty: `The CCTV Store is a trading style of TCS Security (UK) Limited - Company Registration No: 16885465 - VAT Number: GB518921967`.
   - Đánh số trang: `1 / 1`.

### Ngày tạo
📅 2026-11-09

### Cập nhật 📅 2026-11-10 (Sửa lỗi mất lề / không có margin khi Download PDF và Gửi Email)
- **Vấn đề phản hồi**:
  - Khi xem trước (preview) hoặc bấm nút In (Print) từ trình duyệt thì hóa đơn có lề đẹp.
  - Tuy nhiên khi Merchant chọn **Download PDF** hoặc **Gửi Email** trực tiếp từ app, file PDF xuất ra hoàn toàn không có lề (nội dung, logo, bảng sản phẩm dính sát vào 4 mép giấy).
- **Nguyên nhân kỹ thuật**:
  - Backend của app sử dụng engine headless browser (Puppeteer) để render PDF cho tính năng Download và Gửi Email. Engine này kích hoạt chế độ `@media print`.
  - Trong block CSS `@media print` trước đó có khai báo `#{{ pageId }} { padding: 0 !important; }`. Thuộc tính này đã xóa toàn bộ padding lề (`36px 42px`) của trang khi render PDF từ server.
- **Giải pháp xử lý**:
  - Cập nhật `@page { size: auto; margin: 0; }` để triệt tiêu lề mặc định không đồng nhất của trình duyệt.
  - Trong `@media print`: Khai báo lại `#{{ pageId }} { padding: 36px 42px !important; width: 100% !important; max-width: 100% !important; margin: 0 auto !important; }` để giữ nguyên lề chuẩn đều 4 phía khi xuất PDF tải về hoặc đính kèm email.
  - Bổ sung `break-inside: avoid !important;` cho header, addresses, totals và footer để tránh bị cắt trang lỗi.


---

## 📄 wallace.liquid — Hiển thị "TBC" cho phí vận chuyển khi chưa tính phí

### Vấn đề
Khi đơn hàng B2B/Wholesale chưa tính phí vận chuyển (Shopify hiển thị `Shipping: TBC`), template invoice mặc định hiển thị `Free` do `isFreeShipping = true` hoặc phí vận chuyển bằng 0. Khách hàng dễ nhầm lẫn rằng đơn hàng được miễn phí vận chuyển.

### Giải pháp
Cập nhật logic hiển thị phí vận chuyển trong bảng tổng tiền:
- Khi chưa thêm phí vận chuyển (`isFreeShipping`, tên phương thức vận chuyển chứa `Calculated` / `Ready to ship` / `TBC`, hoặc giá trị là `Free` / `0`): Hiển thị **`TBC`**.
- Khi đã tính và cập nhật phí vận chuyển vào đơn hàng: Hiển thị giá trị tiền vận chuyển thực tế (`total.shipping.value`).

### Vị trí chỉnh sửa
Tại dòng ~1982-2005 trong [wallace.liquid](file:///home/jay/Downloads/liquid-20260723T082053Z-1-001/liquid/v2-invoice/wallace.liquid#L1982-L2005):

```liquid
{% assign shippingValueClean = total.shipping.value | remove: '£' | remove: '$' | remove: '€' | strip %}
{% if total.shipping.details.size > 0 %}
  <p class="text-end total-value {{ total.shipping.code }}-value {{ templateSettings.template_static_config.colorSettings.totalValue }}">
    <span class="strikethrough">{{ total.shipping.originalValue }}</span>
    {% if total.shipping.isFreeShipping %}
      <span>Free</span>
    {% else %}
      <span>{{ total.shipping.value }}</span>
    {% endif %}
  </p>
{% elsif total.shipping.isFreeShipping or total.shipping.value == 'Free' or total.shipping.value == 'FREE' or shippingValueClean == '0.00' or shippingValueClean == '0' or total.shipping.valueNumber == 0 %}
  <p class="text-end total-value {{ total.shipping.code }}-value {{ templateSettings.template_static_config.colorSettings.totalValue }}">
    TBC
  </p>
{% else %}
  <p class="text-end total-value {{ total.shipping.code }}-value {{ templateSettings.template_static_config.colorSettings.totalValue }}">
    {{ total.shipping.value }}
  </p>
{% endif %}
```

### Lưu ý quan trọng
- **Không kiểm tra theo tên gói ship (`shippingRateName contains 'Calculated'`)**: Vì khi shop thêm phí ship (ví dụ `£60.00`), tên phương thức vận chuyển của họ vẫn giữ nguyên là *"Calculated once order is ready to ship, UPS"*. Nếu kiểm tra theo tên thì đơn hàng dù đã có tiền ship vẫn bị ép hiển thị `TBC`.
- **Quy tắc chuẩn**:
  - Khi phí ship = 0 / Free / chưa tính $\rightarrow$ Hiển thị **`TBC`**.
  - Khi phí ship > 0 (đã add phí như `£60.00`) $\rightarrow$ Hiển thị **số tiền ship thực tế** (`total.shipping.value`).

### Ngày cập nhật
📅 2026-11-10 (Fix lỗi cấn tên gói ship khi đã add phí £60)





