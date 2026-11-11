# Elpack Invoice Template - Ghi chú sửa lỗi

## 🐛 Lỗi: Chữ "l" bị đậm/nặng nét trong PDF

### Mô tả lỗi
Khi in PDF từ template invoice, chữ **"l"** (chữ L thường) bị hiển thị đậm hơn so với các chữ cái khác. Đặc biệt rõ ràng khi có **"ll"** đi liền nhau, ví dụ:
- "Di**ll**ingen" → "ll" trông đậm hơn hẳn
- "Skalpe**ll**klingen" → "ll" nổi bật bất thường

### Nguyên nhân gốc
Trong CSS của template có thuộc tính:
```css
font-feature-settings: 'liga' off, 'clig' off;
```

Thuộc tính này **tắt ligature** (kết hợp ký tự) của font chữ.

**Ligature là gì?**
- Ligature là tính năng của font chữ giúp kết hợp một số ký tự đi liền nhau (như "ll", "fi", "fl", "ff") thành **1 ký tự duy nhất** được thiết kế tối ưu, nhìn đều và đẹp.

**Khi tắt ligature (`off`):**
- Mỗi chữ "l" được vẽ riêng lẻ → trình render PDF có thể vẽ nét dày mỏng không đều → "ll" trông đậm hơn bình thường.

**Khi bật ligature (`on`):**
- "ll" được vẽ như 1 ký tự tối ưu → nét chữ đều, không bị đậm bất thường.

### Cách sửa
Đổi **tất cả** `'liga' off, 'clig' off` → `'liga' on, 'clig' on` trong file `elpack.liquid`.

```diff
- font-feature-settings: 'liga' off, 'clig' off;
+ font-feature-settings: 'liga' on, 'clig' on;
```

### Vị trí sửa (11 chỗ trong file `elpack.liquid`)

| # | Dòng (khoảng) | Selector CSS |
|---|---------------|-------------|
| 1 | ~324 | `.tracking-info` |
| 2 | ~352 | `#pageId` (global) |
| 3 | ~390 | `.paid-box` |
| 4 | ~416 | `.section-title` |
| 5 | ~496 | `p` (tất cả thẻ p) |
| 6 | ~516 | `.notes-container .section-title.note` |
| 7 | ~527 | `.footer-notes` |
| 8 | ~547 | `.title-column-text` |
| 9 | ~556 | `.total-label` |
| 10 | ~590 | `.grandTotal-label`, `.netPayment-value`, `.balance-value`, `.totalRefund-value` |
| 11 | ~603 | `.grandTotal-value`, `.netPayment-value`, `.balance-value`, `.totalRefund-value` |

### Ngày sửa ban đầu
📅 2026-07-20

---

## 🚀 Cập nhật bổ sung (2026-10-14) — Khắc phục triệt để lỗi chữ "ll" bị đậm (VD: "Kältemittel")

### Vấn đề tái diễn
Khách hàng ELPACK 24 phản ánh chữ "l" / "ll" trong tên sản phẩm / mô tả (ví dụ từ **"Kältemittel"**) vẫn bị đậm bất thường khi xuất PDF trên đơn hàng thực tế (INV-DE-117).

### Nguyên nhân
1. Thuộc tính tối ưu nét chữ trước đó mới chỉ được gán cục bộ cho phần Footer (`.business-footer-wrapper`, `.ustg-note`), chưa bao quát bảng sản phẩm và nội dung chính.
2. Link nạp Google Fonts ban đầu thiếu `wght@300` cho `Roboto`, khiến trình duyệt tự kích hoạt font synthesis làm méo / dày nét chữ khi render trọng số 300.

### Giải pháp toàn cục đã áp dụng:
1. **Google Fonts Link**: Nạp đầy đủ trọng số `300, 400, 500, 700` cho cả `Roboto` và `Inter`.
2. **Cấu hình toàn cục trên `#pageId` và `#pageId *`**:
   - `font-feature-settings: 'liga' on, 'clig' on, 'calt' on !important;`
   - `font-variant-ligatures: normal !important;`
   - `-webkit-font-smoothing: antialiased !important;`
   - `-moz-osx-font-smoothing: grayscale !important;`
   - `text-rendering: optimizeLegibility !important;`
   - `font-synthesis: none !important;`
   - `-webkit-text-stroke: 0px !important;`
3. **Đồng bộ trong `@media print`**: Đảm bảo chế độ in / render PDF áp dụng chính xác các thuộc tính trên cho toàn bộ trang và bảng hàng hóa.

### Ngày sửa
📅 2026-10-14

