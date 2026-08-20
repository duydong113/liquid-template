# ❌ Các Case Phải Giải Quyết Bằng Code App (Tầng 3)

> Tài liệu tổng hợp những request **KHÔNG THỂ** sửa bằng template (HTML/CSS/Liquid).
> Mỗi case có: mô tả vấn đề, lý do, hướng giải quyết, và workaround tạm (nếu có).

---

## Mục A: Data Chưa Được Fetch (Chưa Lấy Về)

Đây là những trường hợp **data có tồn tại trên Shopify**, nhưng App Backend **chưa có code để đi lấy** → template không có data để hiển thị.

---

### A1. Metafield Chưa Được Fetch

**Mô tả:** Merchant lưu data tùy chỉnh trong metafield (ví dụ: ghi chú giao hàng, mã PO nội bộ, số VAT khách hàng...) nhưng invoice không hiện được.

**Lý do không sửa được ở template:**
- Metafield nằm trên Shopify, nhưng app chưa có dòng code query metafield đó
- Template viết `{{ order.metafields.custom.xyz }}` → ra blank (trống)

**Hướng giải quyết:**
- Dev thêm GraphQL query: `metafields(first: 10) { nodes { namespace key value } }`
- Truyền kết quả vào Liquid context
- Sau đó template dev mới dùng được biến metafield

**Workaround tạm:**
- Nhờ merchant copy data vào **Order Notes** → template hiện `{{ order.notes }}` (đã có sẵn)
- Nhờ merchant thêm vào **Order Tags** → template dùng `{{ order.tags }}` (đã có sẵn)

---

### A2. Tracking Number / Fulfillment Info

**Mô tả:** Merchant muốn hiện tracking number, tên hãng vận chuyển, link tracking trên invoice.

**Lý do không sửa được ở template:**
- Fulfillment data (tracking number, carrier, tracking URL) nằm trong Fulfillment API
- App có thể chưa fetch đầy đủ thông tin fulfillment

**Hướng giải quyết:**
- Dev thêm query: `fulfillments { trackingInfo { number url company } }`
- Truyền mảng fulfillments vào Liquid context

**Workaround tạm:**
- Merchant paste tracking number vào **Order Notes**
- Template hiện: `{{ order.notes }}`

---

### A3. Transaction History (Lịch Sử Thanh Toán)

**Mô tả:** Merchant muốn hiện chi tiết từng lần thanh toán: thẻ nào, bao nhiêu tiền, lúc nào.

**Lý do không sửa được ở template:**
- App chỉ truyền tổng đã thanh toán (`total.paid.value`) vào template
- Chi tiết từng transaction không có trong Liquid context

**Hướng giải quyết:**
- Dev thêm query `OrderTransaction` API
- Truyền mảng transactions vào context: `{ gateway, amount, createdAt, kind }`

**Workaround tạm:**
- Không có workaround phù hợp
- Chỉ có thể hiện tổng đã trả: `{{ total.paid.value }}`

---

### A4. Inventory Level (Tồn Kho)

**Mô tả:** Merchant muốn hiện số lượng tồn kho của sản phẩm trên invoice/packing slip.

**Lý do không sửa được ở template:**
- Data inventory nằm trong Inventory API riêng
- App chỉ lấy data ORDER (mua gì, mua bao nhiêu), không lấy data tồn kho

**Hướng giải quyết:**
- Dev thêm API call đến `InventoryLevel` cho mỗi line item
- Truyền `item.stockLevel` vào context

**Workaround tạm:**
- Không có workaround
- Inventory data hoàn toàn nằm ngoài scope của invoice

---

### A5. Product Cost (Giá Vốn)

**Mô tả:** Merchant muốn hiện giá vốn sản phẩm trên invoice (để tính lợi nhuận, hoặc cho mục đích nội bộ).

**Lý do không sửa được ở template:**
- Cost price nằm trong `inventoryItem.unitCost`
- Đây là data nhạy cảm, app không fetch mặc định

**Hướng giải quyết:**
- Dev thêm query: `variant { inventoryItem { unitCost { amount currencyCode } } }`
- Truyền `item.costPrice` vào context

**Workaround tạm:**
- Merchant lưu cost vào **product metafield** → nếu app đã fetch product metafield → có thể hiện được
- Nếu không → không có cách nào

---

### A6. Subscription Info (Thông Tin Đăng Ký)

**Mô tả:** Merchant dùng Shopify Subscriptions, muốn hiện thông tin subscription (chu kỳ, lần thứ mấy...) trên invoice.

**Lý do không sửa được ở template:**
- Subscription data nằm trong Subscription API riêng
- App không tích hợp Subscription API

**Hướng giải quyết:**
- Dev tích hợp Subscription API
- Truyền subscription info vào context

**Workaround tạm:**
- Không có workaround trực tiếp

---

### A7. Line Item Properties / Custom Attributes

**Mô tả:** Merchant bán sản phẩm có tùy chọn riêng (ví dụ: khắc tên, chọn màu tùy chỉnh) lưu trong line item properties. Muốn hiện trên invoice.

**Lý do không sửa được ở template:**
- Tùy thuộc app đã truyền `item.customAttributes` hay chưa
- Nếu chưa → template không có data

**Hướng giải quyết:**
- Dev thêm `customAttributes { key value }` vào line item query
- Truyền vào context

**Workaround tạm:**
- Nếu app có `isShowProductCustomAttributes` trong schema (đã có!) → bật lên thử
- Nếu data vẫn không hiện → cần dev

---

## Mục B: Logic Tính Toán Mới

Đây là những trường hợp cần **công thức tính toán phức tạp** mà Liquid không hỗ trợ.

---

### B1. Công Thức Tính Giá Khác Mặc Định

**Mô tả:** Merchant muốn giá hiển thị tính theo cách khác (ví dụ: giá sau chiết khấu đại lý, giá theo hợp đồng riêng).

**Lý do không sửa được ở template:**
- Giá (`item.unitPrice`, `item.rowTotal`) được tính sẵn ở backend rồi truyền vào
- Template nhận string đã format (ví dụ: "$140.00"), không phải số thuần
- Liquid không thể tính lại từ string: `"$140.00" | times: 0.9` → LỖI

**Hướng giải quyết:**
- Dev sửa business logic ở backend: thay đổi cách tính giá trước khi truyền vào template

**Workaround tạm:**
- Không có workaround chính xác
- Nếu chỉ cần hiện 1 dòng text thêm (không cần tính toán): thêm HTML tĩnh vào template

---

### B2. Thuế Theo Quy Tắc Đặc Biệt

**Mô tả:** Merchant ở quốc gia có quy tắc thuế đặc biệt (ví dụ: thuế suất khác nhau cho từng loại sản phẩm, thuế nhập khẩu...).

**Lý do không sửa được ở template:**
- Tax calculation xảy ra ở Shopify + App backend
- Template chỉ nhận kết quả cuối cùng (`item.taxAmount`, `total.tax.value`)
- Không thể tính lại thuế ở template

**Hướng giải quyết:**
- Dev sửa tax engine ở backend
- Hoặc merchant cấu hình tax rules trên Shopify Admin

**Workaround tạm:**
- Nếu chỉ cần **hiển thị** tax rate/description → `item.taxDescription` có thể đã có
- Nếu cần **tính lại** → không có workaround

---

### B3. Profit Margin (Biên Lợi Nhuận)

**Mô tả:** Merchant muốn hiện profit = selling price - cost price cho mỗi sản phẩm.

**Lý do không sửa được ở template:**
- Cost price chưa có trong context (xem case A5)
- Selling price là string format, không tính toán được
- Cần cả 2 giá trị dạng số mới tính được margin

**Hướng giải quyết:**
- Dev fetch cost price (case A5) + truyền dưới dạng số
- Tính profit ở backend hoặc truyền raw number cho template tính

**Workaround tạm:**
- Không có workaround

---

### B4. Gộp Sản Phẩm Trùng (Aggregate)

**Mô tả:** Đơn hàng có nhiều line items trùng tên (khác variant), merchant muốn gộp thành 1 dòng, cộng qty.

**Lý do không sửa được ở template:**
- Liquid không hỗ trợ `group by` hoặc aggregation
- Không thể tạo array mới, không có state management
- For loop chỉ lặp qua từng item, không so sánh với item khác hiệu quả

**Hướng giải quyết:**
- Dev xử lý ở backend: group by product name → gộp qty → truyền mảng mới vào context

**Workaround tạm:**
- Sort sản phẩm theo tên: `{% assign sorted = lineItems | sort: "name" %}` → sản phẩm trùng nằm cạnh nhau, dễ đọc hơn
- Không gộp được, vẫn hiện nhiều dòng

---

### B5. Multi-Currency Conversion (Quy Đổi Tỷ Giá)

**Mô tả:** Merchant bán quốc tế, muốn hiện giá bằng nhiều loại tiền trên cùng invoice (ví dụ: vừa USD vừa VND).

**Lý do không sửa được ở template:**
- Cần tỷ giá real-time từ API bên ngoài
- Liquid không thể gọi external API
- Template chỉ có 1 loại currency (shop hoặc customer)

**Hướng giải quyết:**
- Dev tích hợp currency conversion API
- Tính giá quy đổi ở backend → truyền thêm field vào context

**Workaround tạm:**
- Chỉ đổi **ký hiệu** tiền: `{{ price | replace: "$", "₫" }}` → đổi symbol nhưng **không quy đổi** giá trị
- Ghi chú tỷ giá tham khảo bằng text tĩnh trong footer

---

## Mục C: Tính Năng Mới Hoàn Toàn

Đây là những request cần **xây dựng tính năng mới** từ đầu, không liên quan đến rendering template.

---

### C1. Auto-Email Invoice

**Mô tả:** Tự động gửi email invoice (PDF) khi đơn hàng được tạo/thanh toán/hoàn thành.

**Lý do không sửa được ở template:**
- Template chỉ render HTML khi merchant bấm "Print"
- Không có cơ chế tự động trigger
- Cần: webhook listener + PDF generator + email service

**Hướng giải quyết:**
- Dev xây: Shopify Webhook (order/paid) → Generate PDF → Send Email (SendGrid/SES)

**Workaround tạm:**
- Merchant dùng Shopify Flow + email template sẵn (không dùng MS Order Printer)
- Hoặc merchant bấm thủ công: Print → Save PDF → gửi email

---

### C2. Auto Invoice Numbering (Đánh Số Tự Động)

**Mô tả:** Invoice tự tăng: INV-001, INV-002, INV-003... (không theo mã đơn Shopify).

**Lý do không sửa được ở template:**
- Template render **độc lập** mỗi lần → không có "bộ nhớ" giữa các lần render
- Không có database để lưu "số cuối cùng là bao nhiêu"
- Không có counter tự tăng

**Hướng giải quyết:**
- Dev tạo: database table lưu counter + API endpoint + logic tự tăng mỗi lần tạo invoice

**Workaround tạm:**
- Dùng mã đơn Shopify làm số: `INV-{{ order.name }}` → `INV-#1007`
- Dùng prefix/suffix trong schema: `prefixDocumentNumber = "INV-"` + `suffixDocumentNumber = "-VN"`
- Không tự tăng liên tục (1,2,3) nhưng vẫn có mã duy nhất

---

### C3. Bulk Print Với Filter Nâng Cao

**Mô tả:** In hàng loạt invoice nhưng có filter (ví dụ: chỉ đơn trên $100, chỉ đơn từ ngày X đến ngày Y, chỉ đơn chưa in...).

**Lý do không sửa được ở template:**
- Template chỉ xử lý **1 đơn** tại 1 thời điểm
- Filter/search là tính năng UI của app, không phải template

**Hướng giải quyết:**
- Dev xây UI filter mới + backend query với điều kiện

**Workaround tạm:**
- Dùng filter sẵn có của app (nếu có)
- Lọc đơn trong Shopify Admin trước → chọn đơn → bấm Print

---

### C4. Export CSV/Excel

**Mô tả:** Merchant muốn xuất data invoice ra file Excel/CSV.

**Lý do không sửa được ở template:**
- Template chỉ output HTML (để render/PDF)
- Không có export engine cho CSV/Excel format

**Hướng giải quyết:**
- Dev xây export module: query data → format CSV/XLSX → download

**Workaround tạm:**
- Merchant export orders từ Shopify Admin (Orders → Export)
- Không có format invoice, chỉ có raw data

---

### C5. Loại Document Mới (Delivery Note, Quote, Pro-forma...)

**Mô tả:** Merchant muốn tạo loại giấy tờ khác ngoài Invoice/Packing Slip/Refund.

**Lý do không sửa được ở template:**
- App chỉ hỗ trợ document types đã được lập trình
- Mỗi type có data flow riêng (biến khác nhau, logic khác nhau)

**Hướng giải quyết:**
- Dev thêm document type mới vào app: định nghĩa data schema + template mặc định + UI chọn type

**Workaround tạm:**
- Clone template Invoice → sửa title thành "Delivery Note" / "Quotation"
- Bỏ bớt sections không cần (ẩn total, ẩn payment...)
- Hạn chế: data vẫn là data invoice, không có field riêng cho delivery note

---

### C6. Tích Hợp Bên Thứ 3 (ERP, Accounting)

**Mô tả:** Merchant muốn invoice tự đồng bộ sang hệ thống kế toán (QuickBooks, Xero...) hoặc ERP.

**Lý do không sửa được ở template:**
- Cần API integration giữa app và hệ thống thứ 3
- Template chỉ render output, không gửi data đi đâu

**Hướng giải quyết:**
- Dev xây connector module: API authentication + data mapping + sync logic

**Workaround tạm:**
- Merchant export thủ công + import vào hệ thống kế toán
- Dùng Zapier / Make.com để tự động hóa (ngoài app)

---

### C7. Thêm Field Mới Vào Schema (UI Setting Mới)

**Mô tả:** Muốn thêm 1 checkbox/text field mới vào giao diện settings của app mà schema.json chưa có.

**Lý do không sửa được ở template:**
- Schema.json chỉ là **cấu hình**, nhưng schema **parser** (code đọc schema) nằm ở backend
- Nếu thêm field type mới (ví dụ: date picker, multi-select) → backend chưa hỗ trợ render
- Nếu thêm field cùng type có sẵn (checkbox, text) → **có thể sửa schema.json** nhưng cần test kỹ

**Hướng giải quyết:**
- Thêm field cùng type có sẵn: sửa schema.json + cập nhật template → **có thể tự làm** (giữa Tầng 2 và 3)
- Thêm field type mới: dev sửa schema parser

**Workaround tạm:**
- Dùng field `contentFooterText` (RTE) hoặc `additionalInfo` (text) làm nơi merchant nhập nội dung tùy chỉnh
- Không đẹp bằng có UI riêng nhưng vẫn hoạt động

---

## Tổng Hợp Nhanh

| Case | Vấn đề cốt lõi | Workaround có? | Độ khó cho Dev |
|------|----------------|----------------|----------------|
| A1. Metafield chưa fetch | Data chưa lấy | ✅ Dùng tags/notes | Thấp |
| A2. Tracking number | Data chưa lấy | ✅ Paste vào notes | Thấp |
| A3. Transaction history | Data chưa lấy | ❌ Không | Trung bình |
| A4. Inventory level | API khác | ❌ Không | Trung bình |
| A5. Cost price | Data nhạy cảm | ⚠️ Dùng metafield | Thấp |
| A6. Subscription info | API khác | ❌ Không | Cao |
| A7. Custom attributes | Chưa chắc fetch | ⚠️ Thử bật setting | Thấp |
| B1. Công thức giá mới | Logic backend | ❌ Không | Trung bình |
| B2. Thuế đặc biệt | Logic backend | ⚠️ Cấu hình Shopify | Trung bình |
| B3. Profit margin | Cần cost + số thuần | ❌ Không | Trung bình |
| B4. Gộp sản phẩm | Liquid giới hạn | ⚠️ Sort theo tên | Trung bình |
| B5. Multi-currency | Cần external API | ⚠️ Đổi symbol thôi | Cao |
| C1. Auto-email | Tính năng mới | ⚠️ Shopify Flow | Cao |
| C2. Auto numbering | Cần database | ✅ Dùng order.name | Trung bình |
| C3. Bulk print filter | Tính năng UI | ⚠️ Filter Shopify Admin | Cao |
| C4. Export CSV | Tính năng mới | ⚠️ Shopify Export | Cao |
| C5. Document type mới | Tính năng mới | ✅ Clone + sửa title | Trung bình |
| C6. Tích hợp ERP | Tính năng mới | ⚠️ Zapier | Rất cao |
| C7. Schema field mới | Backend parser | ⚠️ Dùng field có sẵn | Thấp-Trung bình |
