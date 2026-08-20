# So sánh invoice1.liquid vs invoice2.liquid

## Kết quả: Chỉ có 1 điểm khác biệt duy nhất

### Vị trí: Phần "Balance / Amount Due" (dòng ~2418-2422)

---

### invoice1.liquid (Tính balance bằng công thức)
```liquid
<p class="text-end total-value {{ total.balance.code }}-value {{ templateSettings.template_static_config.colorSettings.highlightValue }}">
  {% assign balanceAmount = total.grandTotal.valueNumber | minus: amountTransaction %}
  {{ balanceAmount | ms_format_currency: currency: displayCurrencyCode, fractionDigits: fractionDigits, locale: locale }}
</p>
```

**Giải thích:** Tự tính `balanceAmount` = `grandTotal` - `amountTransaction` (tổng đã thanh toán), rồi format currency.

---

### invoice2.liquid (Dùng giá trị balance có sẵn từ hệ thống)
```liquid
<p class="text-end total-value {{ total.balance.code }}-value {{ templateSettings.template_static_config.colorSettings.highlightValue }}">
  <!-- {% assign balanceAmount = total.grandTotal.valueNumber | minus: amountTransaction %}
  {{ balanceAmount | ms_format_currency: currency: displayCurrencyCode, fractionDigits: fractionDigits, locale: locale }} -->
  {{total.balance.value}}
</p>
```

**Giải thích:** Comment out phần tính toán thủ công, thay bằng `{{total.balance.value}}` - lấy trực tiếp giá trị balance từ hệ thống.

---

### Diff tóm tắt

```diff
- {% assign balanceAmount = total.grandTotal.valueNumber | minus: amountTransaction %}
- {{ balanceAmount | ms_format_currency: currency: displayCurrencyCode, fractionDigits: fractionDigits, locale: locale }}
+ <!-- {% assign balanceAmount = total.grandTotal.valueNumber | minus: amountTransaction %}
+ {{ balanceAmount | ms_format_currency: currency: displayCurrencyCode, fractionDigits: fractionDigits, locale: locale }} -->
+ {{total.balance.value}}
```

---

### Tổng kết

| Tiêu chí | invoice1.liquid | invoice2.liquid |
|---|---|---|
| Tổng số dòng | 2302 | 2303 |
| Cách tính Balance | Tự tính: `grandTotal - amountTransaction` | Dùng sẵn: `total.balance.value` |
| Logic | Tính thủ công rồi format currency | Lấy giá trị đã được hệ thống tính sẵn |
| Phần còn lại | **Giống 100%** | **Giống 100%** |
