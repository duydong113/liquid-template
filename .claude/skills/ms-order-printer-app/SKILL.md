---
name: ms-order-printer-app
description: Product knowledge of the MS Order Printer (MS Order Printers ‑ PDF Invoice) Shopify app by Magestore, the app that renders the Liquid templates in this repo. Use when answering how the app behaves, why a field does not show on a PDF, template editor/settings options, email (Send via App / Send via Shopify, email translation, BCC), document numbering (invoice/refund/draft), language/currency, automated tags, e-invoice XML, front-end buttons, POS/Flow/Google Drive integrations, Shopify Sidekick extension, plans and "order used" counting, print/download limits, or when drafting merchant support replies.
---

# MS Order Printer – Kiến thức sản phẩm

Nguồn: Google Doc "MS Order Printers_Training_v1.0" (Magestore, tác giả Ivy Hoang) – https://docs.google.com/document/d/1IEHtdAkNMLr_NmjatUsNFWeF0q2sKvyIjcCLrCCMhJU (đã đồng bộ lần cuối 18/12/2026, gồm cập nhật tháng 12/2026). Dùng file này khi cần hiểu app chạy các template Liquid trong repo, hoặc khi trả lời câu hỏi support/merchant. Chi tiết hơn → đọc lại Google Doc.
Tên nút/menu giữ nguyên tiếng Anh như trên UI.

## 1. Tổng quan
- App Shopify (App Store: "MS Order Printer ‑ PDF Invoice"; trong Theme editor/POS hiện "MS Order Printers"), Magestore (Hà Nội), ra mắt 14/01/2025, Built for Shopify, 5.0/5. Hỗ trợ: chat trên app + email.
- Tạo, thiết kế, tải, in, email chứng từ PDF: Invoice, Packing slip, Receipt, Refund (credit note), Draft order, Custom.
- UI app nhiều ngôn ngữ; PDF dịch sẵn 135+ ngôn ngữ (137 bộ, gồm biến thể như Portuguese BR/PT, Chinese Simplified/Traditional) – bản dịch do máy, merchant chỉnh bằng Translation Override.
- **App không tạo order**: chỉ đọc dữ liệu Shopify tại thời điểm render → áp template → PDF.
- **Field chỉ hiện khi đủ 2 điều kiện**: (1) order có giá trị trong Shopify Order details, (2) field được bật trong template (trong code là các flag `isShow*`). Thiếu thông tin → kiểm tra Order details trước, rồi mới đến Template.
- Dữ liệu đọc từ order: store (tên, địa chỉ, phone, email, logo), customer (tên, shipping/billing address, phone, email), order (số, ngày, payment/fulfillment status, shipping method, note), sản phẩm (tên, variant, SKU, qty, giá, discount), thuế, ship, tổng.
- Cài: Shopify Admin → Apps → install; rồi điền logo + Store Information ở Settings → Store info & privacy.
- Quyền App Store hiển thị: View customer data (nhạy cảm + thiết bị/hoạt động), View staff and contributor data, View and edit store data (customers, products, orders/draft orders/fulfillments/returns, store credit view, Online Store edit, metaobjects view, locales, locations, payment terms). Ngoài ra có Additional data access (merchant tự Enable).
- Tích hợp: Shopify POS, Shopify Flow, Google Drive, SMTP/OAuth email, Customer accounts, Shopify Admin, **Shopify Sidekick** (4.6).

## 2. Kiến thức Shopify liên quan
- Hành trình: Product → Cart → Checkout → Order → Fulfillment → Invoice/Packing slip → Refund.
- Order vs Draft Order: draft do nhân viên tạo (báo giá, đặt hộ), chưa ảnh hưởng stock/doanh thu đến khi thành order; app có tab Drafts (status Open / Completed / Invoice sent).
- Payment status: Pending, Unpaid, Paid, Refunded. Fulfillment status: Unfulfilled, Partially fulfilled, Fulfilled.
- PO Number chỉ có với đơn B2B gắn Company (Customers → Companies). Customer Tax Number ai cũng nhập được. Nút Download invoice có tùy chọn chỉ hiện cho khách B2B.
- Packing slip mặc định không có giá. Credit Note không tạo tự động (khác Refund).

## 3. Templates
- Tab theo loại: Invoice, Packing slip, Refund, Draft order, Receipt, Custom.
- **Mỗi loại chỉ Apply được 1 template.** Muốn dùng thêm: Duplicate → Edit → đổi Type sang Custom (khi in tick Custom + chọn tên file) hoặc sang loại khác (rồi Apply; muốn đổi chữ "Invoice" → "Packing slip" in trên giấy thì sửa code/Translation Override).
- Thao tác: View, Apply, Edit, Duplicate, Delete, New blank template (HTML/CSS/Liquid), Test Print (Save → Test Print → chọn khổ giấy), Reset Default, Save as copy.
- Sửa code an toàn: Duplicate bản gốc (pre-defined) rồi mới chỉnh. Code gồm HTML (cấu trúc) + CSS (định dạng) + Liquid (chèn dữ liệu, vd `{{order.email}}`). Cần Code khi: bố cục khác, logo vị trí riêng, đổi thứ tự dòng, điều kiện hiển thị.
- Template Editor: Name, Type, chế độ **Settings / Code**, Reset, Save as copy, Preview (Sample order hoặc 1 order thật – order thật chỉ gói trả phí), Test Print, View as (khổ giấy, zoom).
- Các section Settings (vd mẫu Newday – Invoice): Magestore Trademark Removal, Logo, Color & Fonts, Store Info & Title, Bill To, Ship To, Order Overview, Item List/Table, Total, Notes & Additional, Signature & Stamp, Others (Term, Conditions…), Footer.

### Giải nghĩa field hay gặp
| Field | Ý nghĩa |
|---|---|
| Store info | Lấy từ Settings chung; muốn riêng thì sửa trong template |
| Invoice no. | Mặc định = Order no. Shopify; Prefix/Suffix thêm trước/sau |
| Order date / Due date / Created at / Fulfill by | Ngày đặt / đến hạn / tạo chứng từ / giao |
| Due date / Payment terms | Due date lấy từ payment terms của order (thường B2B, Net 30), bật ở Order trong Settings template. **Tên điều khoản ("Net 30") template có sẵn không hiện** → chỉnh code với `{{ order.paymentTermsName }}`. XML e-invoice có sẵn payment terms |
| Additional detail (All/exclude/include only) | Dữ liệu ngoài (order tags, metafields, app thứ ba), cấp order hoặc item. Newday: Item list → Custom product attributes |
| Product fields | Lấy từ trang variant |
| Price exclude tax | Giá trước thuế |
| Price (theme cũ) | Checkbox ẩn/hiện cột Price (mặc định hiện); không áp cho Packing slip, Receipt |
| Commercial invoice (HS code) | Mã hải quan, bán quốc tế |
| Payment address | = billing address |
| Shipping rate name | Tên mức phí ship |
| Total discount | Discount cấp order, không lặp discount line item |
| Group tax line | Tách từng loại thuế (India, vài nước EU) |
| Tax exemption | Merchant thiết lập ở product |
| Order paid by customer / refund amount / net payment | Đã trả / đã hoàn / giá trị đơn |
| Social URL | Icon trong PDF bấm mở link |

## 4. Màn hình chính
Menu: Dashboard, Order Printer, Templates, Email, Settings.
- **Dashboard**: Chat now, Recent Orders (Order, Date, Customer, Total, Payment, Fulfillment, Actions), filter (Status, Payment, Fulfillment) + sort, Total orders this period, Order Used (có thể khác Total orders), chart (This billing cycle / This Month). Cột Actions: in/tải/gửi email.
- **Order Printer**: Order limit, Order used, tab Orders/Drafts, Print/Download nhiều đơn (chọn nhiều loại document), Send Email, icon nhanh từng dòng. Trang Preview 1 order: chọn document types, **Quick edit** (chỉ cho lần này, không lưu, không đổi template), Send Email (Customer email / Others nhiều email cách dấu phẩy, CC/BCC, `{{order.email}}`; app xác nhận lại email trước khi gửi).

### 4.4 Email
| | Send via App | Send via Shopify |
|---|---|---|
| Ai gửi | App (email MS cung cấp hoặc email merchant qua SMTP/OAuth) | Notification Shopify |
| PDF | Đính kèm (chỉ PDF; **XML e-invoice không đính kèm**) | Link tải chèn vào email |
| Setup | Sender, template, trigger | Copy code dán vào email template Shopify |

**Send via App**
- Sender: Email provided by MS (tự đặt tên: chỉ số/chữ/dấu chấm) hoặc Use your existing email. Reply-to có thể khác sender. "Always include store email" mặc định tick.
- Default Sending Preferences: Send Emails to customer, BCC, Reply-to. **BCC dùng chung mọi email tự động, không tách theo loại tài liệu** → chỉ BCC invoice: chỉ bật trigger Invoice, hoặc dùng Flow (ô BCC riêng mỗi action). Gửi thủ công Customer/Others không kèm BCC mặc định; chỉ kiểu Custom (tick BCC) mới áp dụng, và chỉ cho lần đó.
- Automated triggers: Order Placed (Invoice), Fulfillment (Packing slip; **gửi mỗi lần fulfillment**, fulfill từng phần → nhiều email), Order Paid, Refund (**mỗi lần hoàn tiền 1 email**). Muốn 1 email khi fulfill đủ → tắt trigger Fulfillment, dùng Flow trigger Order fulfilled + Send Emails.
- Manual: Quick Invoice / Packing Slip / Refund / Draft Order Sending (Order Printer → Action → Send Manual Email).
- Email template mặc định: Order Confirmation (Invoice), Shipping Confirmation (Packing slip), Payment Confirmation (Invoice), Refund Confirmation (Refund), Draft Order Invoice (Draft order), Custom. Email History: filter theo trạng thái (Successfully / Failed / Partially failed; email MS cung cấp có ghi bounce/complaint; email riêng chỉ biết server nhận hay không).
- Email Template Editor: Save/Discard chỉ hiện khi có thay đổi (lúc đó X ẩn, Esc không đóng); Save as Copy tạo "Copy of …" (không auto gửi); **Send Test** = dữ liệu mẫu, PDF mẫu, không tốn số Document Numbering, chưa cấu hình email thì mở form SMTP; Preview chỉ xem (nút Download không bấm được); Name ≤50 ký tự; Documents (≥1, paper size, Download button, PDF attachments); Logo (1–200%, ≤2MB, Reset về logo chung); Style 5 màu (Body, Heading, Content box, Button, Button text) + bo góc 0–50px; Email content (Subject, Heading ≤50, Body **không có màu chữ riêng**, Download button text, Footer message, List variables); Trademark Removal (ẩn footer MS – CS phải mở, áp chung mọi email template). Template lưu trước editor mới giữ nguyên nội dung/màu cũ đến khi đổi màu Body.
- Biến email: `{{invoice_number}}`, `{{order_name}}`, `{{po_number}}`, `{{customer_first_name}}`, `{{customer_last_name}}`, `{{company_name}}`, `{{fulfillment_tracking_company}}`, `{{fulfillment_tracking_numbers}}`.
- Kết nối: Google/Microsoft/Zoho (OAuth) hoặc SMTP custom (App Password = mật khẩu 1 lần do provider tạo; lấy: hỏi email → tra MX Toolbox ra provider → "How to get App Password" + provider; bật 2FA). Đổi tên người gửi Gmail: Gmail Settings → Accounts → Edit info.

**Language & Translation của email (mới)**
- Email gửi theo ngôn ngữ khách (theo quốc gia của địa chỉ; dùng **ngôn ngữ chính của quốc gia**, không xét tỉnh/bang – vd Canada → English). Ưu tiên Translation override, không có thì AI dịch. Độc lập với ngôn ngữ PDF.
- Tùy chọn: Current language (mặc định English), Translate this email to other language (mặc định tắt → luôn gửi bản gốc), Detect language by Customer (mặc định)/Billing/Shipping, Translation override (5 field: Subject, Heading, Body, Download button text, Footer message; ô trống → email trống ô đó; override không tốn token, chạy cả khi hết hạn mức).
- AI dịch 1 lần rồi lưu, giữ `{{...}}`; sửa field nào dịch lại field đó; đổi Current language dịch lại cả template. Preview/Send test luôn hiện bản gốc. Áp dụng cho email tự động, thủ công, Flow; footer MS và Unsubscribe cũng dịch.
- Theo gói: Free chỉ chọn Current language (còn lại khóa); Go/Early 20.000 token AI/chu kỳ; Gain 60.000. Dùng chung mọi template, reset theo billing (gói năm: mỗi 30 ngày), merchant không xem được số token; hết → banner "Email translation limit reached". Hạ về Free: ngừng dịch, giữ cấu hình.
- Lỗi: 1 field dịch lỗi (AI lỗi 3 lần/hết hạn mức) → cả email gửi bản gốc, Email History không báo; lúc dịch email Pending tối đa ~4 phút.

**Send via Shopify**: Email → tab Send via Shopify; chọn Document, PDF paper size, Link text, Email to send document link (Order confirmation, Order refund, Order canceled, Draft order invoice, Shipping confirmation, POS and mobile receipt) → Copy code → dán vào Shopify notification.

### 4.5 Settings
- **Store info & privacy**: Logo & Signature (≤2MB, svg/gif/jpg/png), Store Information (name, company name, email/phone, address, Registration number, domain, additional info), Store Tax Number(s) (nhiều nước; Default hoặc Auto detect theo Customer/Billing/Shipping, ngoài danh sách → default), Social Profiles, **Order ID regex** (vd `[^#]` bỏ dấu #, chỉ áp cho tài liệu của app: in, tải, email), Additional data access (Metaobject, Store credit, Draft order editing).
- **Document options**:
  - PDF Title/Filename: `{{document_type}}`, `{{order_number}}`, `{{company_name}}`, `{{customer_first_name}}`, `{{customer_last_name}}` (+ `{{invoice_number}}`); "Always use lowercase for variables" mặc định bật (áp PDF, ZIP, file đính kèm email).
  - Language (3 lớp): Auto-detect (theo Customer/Billing/Shipping address) → Translation Override (wording merchant sửa, ưu tiên hơn dịch máy) → Default fall-back (vd Thái chưa add → English).
  - Currency: Store currency hoặc Customer currency (market/checkout currency); Min/Max fraction digits.
  - **Document Numbering** (mọi gói, gồm Custom numbering thủ công): 3 dãy **độc lập** Invoice, Refund, **Draft order** (invoice 100 và draft 100 cùng tồn tại). Start number, When to number (Invoice: *Order is created* giữ chỗ ngay / *Order is paid* chỉ khi Fully paid sau lúc Save, đã có số thì giữ nguyên; Draft: chỉ *Draft order is created*, draft tạo trước Save không có số), Effective for/Active date, "Number invoices/draft orders from POS as well" (draft POS mặc định không tick), Reset numbering (draft reset không ảnh hưởng invoice/refund). Draft numbering mặc định OFF; số hiện ở field Invoice number của tài liệu Draft order; tab Drafts hover tên draft thấy "DFT No: …"; `{{invoice_number}}` trong filename cũng lấy số này. Draft → order: hai số không liên quan.
    - Thủ công invoice: Order Printer → chọn order → More action → Custom numbering (ghi đè, cả order cũ). Thủ công draft: tab Drafts → More actions → Custom draft order numbering (Continue from current / Start numbering from, Replace existing / Skip numbers already used); gỡ: Clear custom draft order number; dùng được cả khi toggle OFF.
  - Split Packing Slip (tick nhiều): theo fulfillment location / status / time.
  - Download: ZIP nhiều PDF hoặc 1 PDF; Arrange by order hoặc by document type.
  - **Automated tags** (mọi gói, mặc định tắt): when = printed/downloaded/sent (mặc định 2 mục đầu, không được rỗng); format mặc định `{{document_type}} {{action}}` (chỉ 2 biến này; dấu phẩy tách nhiều tag); biến luôn tiếng Anh (chữ cố định tự gõ ngôn ngữ nào cũng được), ≤55 ký tự (cắt). Có gắn: in/tải trong app, Shopify Admin, POS, email thủ công/tự động/Flow (gửi thành công). Không gắn: khách tự tải storefront, nút Download trong email, Drive, external link, sample, bị chặn hạn mức. Draft order cần Draft order editing access. Không gắn bù đơn cũ; đã có tag thì không thêm; xóa tag thì lần sau gắn lại; đổi format/tắt không xóa tag cũ; lỗi tag không chặn in và không báo; ~1 phút mới hiện.
  - **E-invoicing XML** (UBL 2.1 / Peppol BIS 3.0; mọi gói): bật Enable e-invoice compatibility + Download as ZIP + tick Invoice và/hoặc Credit note. Credit note chỉ order Refunded/Partially refunded (mỗi lần hoàn 1 file, kể cả hoàn thủ công/chỉ ship; file tên theo Filename format, vd `MS_refund_#1001.xml`, hoàn nhiều lần thêm (1),(2)); không draft/POS; không tính order used; tạo XML lỗi → cả lượt tải fail; XML chỉ có khi tải ZIP trong app (không đính kèm email, không gửi lên Peppol); có BillingReference tới invoice gốc.
- **Front-end Button**: Download invoice (Order page, Order Status, Thank You; giới hạn all/paid/fulfilled/B2B; chọn template khách tải) và Collect Customer Tax Number (Cart page, Cart drawer, Profile/Order status/Thank you; lưu Customer Metafields; phải bật App embed + add block + bật checkbox Customer Tax Number trong template). Cấu hình bằng Configure in theme editor → Add block.
- **Integrations & sync**: POS (Activate in POS, "Print with MS Order Printer" ở Order details/Post-purchase, tính order used), Flow, Google Drive, Email (Send test, Disconnect), Download link for external systems (CS mở; Magestore chỉ tạo link), Additional Data Access.

### 4.6 Shopify Sidekick (từ cập nhật 12/2026)
- Extension cho Sidekick (AI trong Shopify admin), mọi gói, mọi staff có quyền dùng app. Merchant hỏi **bằng tiếng Anh và nêu tên "MS Order Printer"**, nếu không Sidekick có thể trả dữ liệu Shopify thay vì của app.
- Làm được: tra cứu dữ liệu app (tài liệu của order/draft, số invoice/refund, lịch sử email, email settings, template, settings, mức dùng gói; kèm link đúng trang); trả lời "how to" từ 1–2 bài help center (có Sources, không có bài → gợi ý chat support); mở trang app và **điền sẵn** (email settings, email template, GUI template kể cả template có sẵn, Settings: Store info & privacy, Document options, Front-end button, Language & currency, Integrations & sync); copy/delete/apply template → gửi link trang Templates (mở sẵn tab), merchant tự bấm.
- **Chỉ mở + điền, không tự Save/gửi/xóa**; trang có thay đổi chưa lưu → Sidekick không điền, nhắc Save/Discard; giá trị sai (email sai, màu không phải hex) không điền, giữ giá trị cũ; sửa code template có sẵn vẫn phải tạo copy trước. Không thấy mật khẩu SMTP, token, kết nối Drive. "Sidekick nói đã đổi mà app không đổi" → hỏi đã bấm Save chưa. Cấu hình ở bên thứ ba/Online Store editor → chỉ gửi link/bài hướng dẫn.

## 5. How-to nhanh
- In: Order Printer → tick đơn (tab Orders hoặc Drafts) → Print/Download → Document type → By orders / By document type → chọn khổ giấy. Thứ tự file theo Document organization.
- Nhiều đơn: tải dần (Checking… → Loading document X/Y → All documents loaded); lỗi tự retry 1 lần rồi "N document(s) failed" + retry; đổi loại tài liệu khi đang tải được; in sớm → nút "Print (partial)"/"Download (partial)" (báo in thiếu đơn → hỏi có chữ "(partial)" không); order used chỉ tính order thực sự in/tải; mobile: bấm Preview để xem. Filter: nút Filter (Ctrl+F) → Add Filter (Payment Status, Fulfillment Status, Status).
- **Giới hạn**: tối đa 50 orders/lần (draft cũng vậy; chọn đúng 50 vẫn được). Số file = orders × số loại document (mỗi custom template = 1 loại); số orders tối đa = số file tối đa ÷ số loại, không quá 50.

| Nơi | Orders tối đa | File tối đa |
|---|---|---|
| Shopify Admin → Orders → Print | 50 | 50 (Invoice + Packing slip → 25 orders) |
| Shopify Admin Orders/Draft → Download | 50 | 150 |
| Trong app | 50 | 150 |
| Trang 1 order (Admin) / POS | 1 | 20 loại |
| Khách (Download Invoices ở customer account) | 10 | — |
  Lỗi: "Please select less than 50 orders…" (popup Selection limit exceeded) → chia lượt/Filter; "You've selected too many orders or document types…" → bớt loại, bớt order, hoặc dùng Download. >20 orders/file xử lý nền, tối đa ~5 phút, quá thì chuyển kỹ thuật. Bị chặn dưới 50 order → kiểm tra Order used vs Order limit.
- Đổi "Invoice" → "Tax Invoice"/"Receipt": Settings → Language & currency → Document Language & Translations → Translation Override → + ngôn ngữ (đúng ngôn ngữ khách nhận) → Edit → General → Save.
- Ép tiếng Anh: bỏ tick Auto-detect, Default Language = English.
- Nhãn 4×6: popup in → Paper size Custom, 4 × 6 inch.
- Send via Shopify: Email → Send via Shopify → chỉnh Document/paper size/Link text/Email → Copy and go to paste code → Edit code → dán sau `<p>You'll receive separate emails for any gift cards.</p>` và `{% endif %}` (~dòng 53–60) → Save.
- Send via App: Settings/Configure now → Sender + kết nối → Default Sending Preferences → Email Template → bật trigger + chọn đúng template; thủ công: tab Manual Email.
- Download button cho khách: Settings → Front-end button → Configure in theme editor → Add block "Download Invoice: Order Status/Thank you page" → Save → quay lại app chọn template. Nhiều đơn/draft cũng Add block, nhập tên nút.
- Store Tax Number: Settings → Store Tax Number → Add → Templates → Edit → Store Information → Registration details → Add Store Tax Number → Default hoặc Auto-detect.
- Customer Tax Number: Front-end button → Collect Customer Tax Number → Collect in Cart Page → Theme Editor Add section "Collect Tax Number in Cart page" + App embed → Edit Template → Customer → tick Customer Tax Number. Nguồn (mọi loại trừ Receipt): **Shopify-collected** (checkout "Company VAT number", bật ở Settings → Checkout, chỉ khi dùng Shopify Tax EU/UK; mặc định template mới) hoặc **MS-collected** (ô của app; khóa nếu chưa setup; template cũ giữ MS-collected). Order không có mã từ nguồn đã chọn → không hiện.
- Google Drive: Settings → Online storage sync → Connect → Upload Folder (Folder ID = phần sau `folders/`; tài khoản phải có quyền thư mục) → bật Automatically upload → trigger: Order placed (Invoice, Packing slip, Custom), fulfilled (Packing slip, Custom), paid (Invoice, Custom), refunded (Refund, Custom). Từ 12/2026 Drive kết nối qua Google Cloud project riêng tách Gmail (màn hình cấp quyền có thể khác); shop cũ không bị ngắt, chỉ Change account mới chuyển project. Change account gỡ quyền tài khoản cũ (hủy/lỗi giữa chừng → giữ cũ). Disconnect Gmail gỡ quyền Google trừ khi Drive dùng chung tài khoản kết nối cũ; nhiều store chung 1 tài khoản chỉ gỡ khi store cuối ngắt. Vẫn thấy app trong myaccount.google.com/connections = đúng thiết kế trong các trường hợp trên; uninstall và Disconnect Microsoft chưa gỡ quyền. Chỉ có Change account, không có Disconnect Drive.
- POS: Settings → Integrations → Activate in POS → bật Print with MS Order Printer → Save; trong POS: All Orders → đơn → Print with MS Order Printer → Document Type → Print.
- Flow: Settings → Integrations → Configure on Shopify Flow → Create Workflow → trigger → Action MS Order Printer: **Send Emails** (Email Template ID, Send to `{{order.email}}`, CC/BCC), **Upload to Google Drive** (Folder ID; Invoice/Packing Slip/Refund/Draft Order = template đang Apply; Custom Template cần Template ID; Get Draft Order Info `{{draftOrder.id}}`). Refund đính kèm = lần hoàn mới nhất. Lọc ngày/người nhận/quốc gia/tag → Condition trong Flow. Flow không tự chặn gửi trùng → bật Automated tags "Email is sent" + Condition "không có tag" và tắt trigger tự động tương ứng. Email MS cung cấp: Flow chỉ gửi được ở gói trả phí/Early; Free phải dùng email riêng.

## 6. Gói & order used
| Gói | Giá | Hạn mức / tính năng |
|---|---|---|
| Free | 0 | 100 orders/tháng; template, print/download, auto-send **từ email riêng**, front-end button, auto-detect ngôn ngữ/tiền tệ, quick edit, chat+email support |
| GO | $6.99/tháng, trial 14 ngày | Không giới hạn; + auto-send từ cả email MS; tự dịch email (20.000 token AI/chu kỳ) |
| GAIN | $29.99/tháng | Không giới hạn; + Bespoke template creation, Priority Customization Support; tự dịch email 60.000 token |
(Gói "Early" cũng được nhắc ở phần Flow/translation như gói trả phí.)

- **Order used** tăng khi Print / Download / Export ở bất kỳ đâu (app, Shopify Admin, POS, khách tự tải storefront, external link). Email, Google Drive auto upload, Flow, XML **không** tăng. Draft order dùng chung hạn mức. Nhiều hành động trên 1 order = 1 (vd in + tải #1001 = 1; chỉ gửi email #1002 = 0).
- Reset mỗi 30 ngày (gói tháng theo ngày billing Shopify; Free/gói năm theo chu kỳ từ ngày bắt đầu, không theo tháng dương lịch).
- Hết hạn mức: email tự động & Drive upload bị chặn, app email báo chủ shop.

## 7. FAQ / Troubleshooting
- Tax không hiện → xin ảnh Order details; order không có thuế trong Shopify; thuế chỉ có với order tạo sau khi set up thuế → Shopify Support.
- Dán code Send via Shopify không thấy link → xin ảnh đoạn code, dán lại đúng vị trí.
- Email Failed / không nhận → Email History; Settings → Integrations & sync → Email → Re-connect/Change.
- Email vào Spam → do provider người nhận; email riêng: kiểm tra SPF/DKIM/DMARC (hay gặp với SMTP), ưu tiên Google/Microsoft hơn SMTP, template đơn giản; email MS cung cấp (domain chung, chung uy tín) dễ bị lọc hơn → khuyên dùng email riêng. Xin header gốc (Gmail ⋮ → Show original), xem SPF/DKIM/DMARC PASS/FAIL, chuyển technician.
- Packing slip muốn hiện giá → bật Unit price & Total trong Settings template, hoặc Duplicate rồi sửa code.
- Hiện tất cả discount ở Total → Edit template → Total → Order discount → Discount details (+ Shipping discount). Shopify không cho lý do discount từng line item.
- Gỡ branding footer template → Magestore Trademark Removal; ô "Hide Created by MS Order Printer" khóa đến khi CS bật (miễn phí, mọi gói, "Contact us for free"). Bỏ ghi chú chân email → Email Template → Footer (touchpoint).
- Biết đơn đã in/gửi → Automated tags rồi lọc theo tag. Draft không có tag → kiểm tra Draft order editing access.
- Không đóng được Email Template Editor → còn thay đổi chưa lưu: Save hoặc Discard.
- Sửa đơn/hoàn tiền một phần sau khi gửi hóa đơn → in lại ra dữ liệu mới (app lấy dữ liệu mới nhất mỗi lần); **app không lưu PDF cũ** (chỉ còn trong email đã gửi hoặc Google Drive); hoàn một phần dùng Refund (credit note).
- Order is paid nhưng chưa có số invoice → kiểm tra Fully paid, thanh toán sau lúc Save và trong Active date; trước Save/lúc OFF không đánh bù → Custom numbering thủ công. Email order paid hiện mã order Shopify → đánh số lỗi nên fallback, không tự gửi lại.
- Email không được dịch → (1) Free, (2) chưa bật Translate, (3) địa chỉ dò không có quốc gia, (4) ngôn ngữ khách = ngôn ngữ gốc, (5) banner hết hạn mức, (6) AI lỗi tạm thời. Dịch sai ngôn ngữ → xem Detect language by. Ô trống → điền đủ 5 field override.
- Custom numbering, e-invoice XML, Automated tags: mọi gói.
- Sidekick trả sai → hỏi bằng tiếng Anh + nêu tên app.

## 8. Quy trình CS
1. Xác định bối cảnh (loại tài liệu, order, in từ đâu: app/Admin/POS).
2. Xin bằng chứng (ảnh Order details, code, lỗi, email/provider).
3. Đối chiếu Order details trước, Template sau.
4. Hướng dẫn từng bước kèm đường dẫn menu chính xác, nói rõ phần nào cấu hình trên Shopify.
5. Xác nhận kết quả, bổ sung FAQ nếu mới.

Triệu chứng → kiểm tra đầu tiên: thiếu thông tin → Order details/field bật/thuế; không nhận email → Email History, kết nối, Sender/Reply-to, spam; không thấy link/nút Download → code Send via Shopify / add block + Save Theme Editor; sai ngôn ngữ/tiền tệ → Document options; sai số invoice → Document Numbering hoặc Custom numbering; packing slip lẫn kho → Split Packing Slip; muốn mẫu riêng → Duplicate + code hoặc GAIN (Bespoke).

Touchpoint (cơ hội hỗ trợ + xin review): gỡ Trademark template, gỡ footer email, mở Download link for external systems, hỗ trợ code/template custom.
Giới hạn trách nhiệm: thiết lập thuế là việc của Shopify; external link chỉ tạo link; không cam kết chất lượng dịch tự động.
