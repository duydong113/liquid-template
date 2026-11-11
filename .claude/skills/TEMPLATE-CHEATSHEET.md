# Template Coding Cheat Sheet

## Pattern Selection

| Aspect | v2-Template | Newday-Template |
|--------|------------|-----------------|
| **Best For** | High customization, UI settings | Flexible data, many sources |
| **Config** | `templateSettings.*` | `custom.*` + note parsing |
| **Fallback** | Simple defaults | Multi-level chains |
| **Complexity** | Higher | Medium |
| **Maintainability** | Easier for UI | Easier for devs |

## Essential Code Blocks

### 1. Data Setup
```liquid
{% assign total = orderTotal %}
{% assign lineItems = invoice.lineItems | default: order.lineItems %}
{% assign note_text = order.note | default: order.notes | default: "" %}
{% assign pageId = documentId %}
```

### 2. Date Handling
```liquid
{% assign reversedTimezoneOffsetMinutes = 0 | minus: shop.timezoneOffsetMinutes %}
{% assign dateFormat = "%d/%m/%Y %H:%M:%S" %}
{% assign formattedDate = orderDate | date: dateFormat, reversedTimezoneOffsetMinutes %}
```

### 3. Logo & Sizing
```liquid
{% assign templateLogo = templateSettings.heading_config.logoUrl | default: logoUrl %}
{% assign logoWidth = templateSettings.template_static_config.logoWidth 
  | times: templateSettings.heading_config.logoSize 
  | divided_by: 100 %}
```

### 4. Color Config (v2)
```liquid
{% if templateSettings.style_config.colorStyle contains 'colorful' %}
  {% assign mainColor = templateSettings.style_config.color.colorful | ms_get_field: 'primary' %}
{% else %}
  {% assign mainColor = templateSettings.style_config.color.simple | ms_get_field: 'primary' %}
{% endif %}
```

### 5. Multi-Level Fallback (Newday)
```liquid
{% assign value = 
  custom.customer.field.value | default: custom.customer.field | 
  default: custom.field.value | default: custom.field | 
  default: hardcoded_fallback
%}
```

### 6. Note Parsing (Newday)
```liquid
{% if note_text contains "#ANNOTATION:" %}
  {% assign extracted = note_text | split: "#ANNOTATION:" | last | split: "#" | first | strip %}
{% endif %}
```

### 7. Print Styles
```html
<style>
  #{{ pageId }} {
    -webkit-print-color-adjust: exact !important;
    print-color-adjust: exact !important;
    color-adjust: exact !important;
    font-family: Arial, Helvetica, sans-serif;
    font-size: 12.5px;
    color: #171717;
  }
</style>
```

### 8. Dynamic Column Count
```liquid
{% assign column_count = 1 %}
{% if templateSettings.product_config.isShowProductImage %}
  {% assign column_count = column_count | plus: 1 %}
{% endif %}
{% if templateSettings.product_config.isShowProductPrice %}
  {% assign column_count = column_count | plus: 1 %}
{% endif %}
```

### 9. Conditional Section Display
```liquid
{% if templateSettings.product_config.isShowProductImage %}
  <th>Image</th>
{% endif %}

{% if templateSettings.product_config.isShowProductQuantity %}
  <td>{{ item.quantity }}</td>
{% endif %}
```

### 10. Product Table Loop
```liquid
<table>
  <tbody>
    {% for item in lineItems %}
      <tr>
        <td>{{ item.title }}</td>
        <td>{{ item.quantity }}</td>
        <td>{{ item.price | money }}</td>
        <td>{{ item.total | money }}</td>
      </tr>
    {% endfor %}
  </tbody>
</table>
```

## Common Filters

| Filter | Input | Output | Example |
|--------|-------|--------|---------|
| `money` | 10.5 | $10.50 | `{{ price \| money }}` |
| `ms_get_field` | object | value | `config \| ms_get_field: 'key'` |
| `ms_liquid_date_format` | string | format | `timeFormat \| ms_liquid_date_format` |
| `date` | date | string | `now \| date: '%m/%d/%Y'` |
| `split` | string | array | `text \| split: '#'` |
| `first` | array | item | `array \| first` |
| `last` | array | item | `array \| last` |
| `strip` | string | string | `text \| strip` |
| `default` | any | any | `value \| default: 'fallback'` |
| `plus` | number | number | `count \| plus: 1` |
| `times` | number | number | `width \| times: 2` |
| `divided_by` | number | number | `total \| divided_by: 2` |

## Quick Fixes

| Problem | Solution |
|---------|----------|
| Colors not printing | Add `-webkit-print-color-adjust: exact !important;` |
| Dates wrong timezone | Use `0 \| minus: shop.timezoneOffsetMinutes` |
| Field is blank | Add `\| default: 'value'` |
| Table overflow | Set `<table style="width: 100%;">` |
| Logo too big/small | Adjust `logoSize` multiplier |
| Missing settings | Check `templateSettings.*` structure |
| Note parsing fails | Verify `#ANNOTATION:` format matches exactly |
| Extra spaces in output | Use `\| strip` filter |
| Line breaks not showing | Use `\| newline_to_br` filter |

## File Structure

```
.claude/skills/
├── template-builder.md          ← Task guidance
├── template-generator.md        ← Full reference guide
├── template-examples.md         ← Runnable code examples
└── TEMPLATE-CHEATSHEET.md      ← This file
```

## Quick Start

1. **Choose pattern**: v2 (settings-driven) or Newday (flexible)
2. **Copy example**: Use matching example from template-examples.md
3. **Customize**: Replace company names, colors, fields
4. **Test**: Verify with sample data, check print preview
5. **Debug**: Use this cheatsheet for quick fixes

## Testing Quick List

- [ ] All fields display (no blanks)
- [ ] Colors print correctly
- [ ] Dates show correct timezone
- [ ] Tables fit on page
- [ ] Logo displays
- [ ] No JavaScript errors
- [ ] Note parsing works (if used)
- [ ] Settings are applied correctly (v2)

## Need Help?

1. **Reference**: Check template-generator.md for patterns
2. **Examples**: Copy from template-examples.md matching your pattern
3. **Quick Fix**: Look up issue in "Quick Fixes" table above
4. **New Approach**: Try combining both patterns for robustness
