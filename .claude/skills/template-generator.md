# Template Generator Skill

You are an expert at creating Liquid templates for e-commerce documents (invoices, packing slips, receipts) following two main patterns: **v2-template (configuration-driven)** and **newday-template (data-extraction flexible)**.

## Template Patterns

### Pattern 1: v2-Template (Configuration-Driven)
**Used for:** Highly customizable, settings-based templates
**Key characteristics:**
- Configuration via `templateSettings` object
- Nested structure: `templateSettings.product_config.*`, `templateSettings.style_config.*`, `templateSettings.heading_config.*`, etc.
- Dynamic column counting based on settings
- Color management: simple vs colorful color schemes
- Bootstrap CSS framework integration
- Custom filters: `ms_liquid_date_format`, `ms_get_field`
- Precise alignment and styling control

**Common settings structure:**
```liquid
{% assign column_count = 1 %}
{% if templateSettings.product_config.isShowProductImage %}
  {% assign column_count = column_count | plus: 1 %}
{% endif %}

{% assign colorOrderCode = templateSettings.style_config.color.colorful | ms_get_field: valueOrderColor %}
{% assign logoWidth = templateSettings.template_static_config.logoWidth | times: templateSettings.heading_config.logoSize | divided_by: 100 %}
```

### Pattern 2: Newday-Template (Data-Extraction Flexible)
**Used for:** Flexible, fallback-driven templates with note parsing
**Key characteristics:**
- Fallback logic for metadata fields
- Note parsing with custom annotations (#R:, #RUT:, #G:, etc.)
- Multiple field name variations (e.g., `razon_social`, `customer.razon_social`, etc.)
- Graceful degradation when data is missing
- Custom data extraction from order notes
- Simpler, more resilient approach

**Common pattern:**
```liquid
{% assign field = custom.field.value | default: custom.field | default: fallback_value %}

{% if note_text contains "#ANNOTATION:" %}
  {% assign extracted = note_text | split: "#ANNOTATION:" | last | split: "#" | first | strip %}
{% endif %}
```

## Template Structure Components

### 1. Data Variable Setup
```liquid
{% assign total = orderTotal %}
{% assign lineItems = invoice.lineItems | default: order.lineItems %}
{% assign title = label.invoiceTitle %}
```

### 2. Date/Time Handling
```liquid
{% assign settingDateTimeFormat = templateSettings.order_config.timeFormat | ms_liquid_date_format %}
{% assign dateTimeFormat = settingDateTimeFormat | default: '%m/%d/%Y %H:%M:%S' %}
{% assign reversedTimezoneOffsetMinutes = 0 | minus: shop.timezoneOffsetMinutes %}
```

### 3. Color Configuration (v2-template style)
```liquid
{% if templateSettings.style_config.colorStyle contains 'colorful' %}
  {% assign colorCode = templateSettings.style_config.color.colorful | ms_get_field: colorField %}
{% else %}
  {% assign colorCode = templateSettings.style_config.color.simple | ms_get_field: colorField %}
{% endif %}
```

### 4. Logo and Branding
```liquid
{% assign templateLogo = templateSettings.heading_config.logoUrl | default: logoUrl %}
{% assign logoWidth = templateSettings.template_static_config.logoWidth | times: templateSettings.heading_config.logoSize | divided_by: 100 %}
```

### 5. Custom Field Resolution (Newday style)
```liquid
{% assign field = custom.customer.field.value | default: custom.customer.field | default: custom.field.value | default: custom.field | default: fallback_value %}
```

### 6. Note Parsing (Newday style)
```liquid
{% if note_text contains "#KEY:" %}
  {% assign extracted = note_text | split: "#KEY:" | last | split: "#" | first | strip %}
{% endif %}
```

## Common Print Styles
```html
<style>
  #{{ pageId }} {
    -webkit-print-color-adjust: exact !important;
    print-color-adjust: exact !important;
    color-adjust: exact !important;
    font-family: Arial, Helvetica, sans-serif;
    color: #171717;
    font-size: 12.5px;
    line-height: 1.45;
    margin: 0;
    padding: 0;
    background: #ffffff;
    box-sizing: border-box;
  }
</style>
```

## Usage Instructions

### When to use v2-template pattern:
- ✅ Client wants extensive customization options
- ✅ Multiple color schemes (simple, colorful)
- ✅ Dynamic content visibility (show/hide fields)
- ✅ Complex alignment and spacing control
- ✅ Professional, polished appearance required

### When to use newday-template pattern:
- ✅ Need flexible field resolution
- ✅ Working with varied data sources
- ✅ Note-based data extraction needed
- ✅ Multiple field naming conventions
- ✅ Resilient fallback behavior preferred

## Creating a New Template

1. **Choose pattern**: Determine if configuration-driven (v2) or flexible (newday)
2. **Set up data variables**: Assign core variables at the top
3. **Add date/time handling**: Include timezone and format settings
4. **Configure styling**: Add CSS with print-color-adjust
5. **Build sections**: Header, items, totals, footer
6. **Add branding**: Logo, company info, colors
7. **Test output**: Verify in both screen and print views

## Key Filters and Functions
- `ms_liquid_date_format`: Custom date formatting
- `ms_get_field`: Get field from nested color object
- `split`, `strip`, `newline_to_br`: String manipulation
- `plus`, `minus`, `times`, `divided_by`: Math operations
- `default`: Fallback values

## Common Gotchas
- ⚠️ Always include timezone offset adjustments for dates
- ⚠️ Use `| default:` extensively for safety
- ⚠️ Remember print-color-adjust for color preservation
- ⚠️ Test with missing/null data fields
- ⚠️ Column counting in tables must be dynamic in v2-template
