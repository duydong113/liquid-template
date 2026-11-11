# Template Coding Examples

## Example 1: v2-Template Invoice (Configuration-Driven)

```liquid
{% comment %} Data Setup {% endcomment %}
{% assign total = orderTotal %}
{% assign lineItems = invoice.lineItems %}
{% assign pageId = documentId %}
{% assign defaultAlignment = templateSettings.template_static_config.alignment.default | default: 'center' %}

{% comment %} Date Configuration {% endcomment %}
{% assign settingDateTimeFormat = templateSettings.order_config.timeFormat | ms_liquid_date_format %}
{% assign dateTimeFormat = settingDateTimeFormat | default: '%m/%d/%Y %H:%M:%S' %}
{% assign reversedTimezoneOffsetMinutes = 0 | minus: shop.timezoneOffsetMinutes %}

{% comment %} Color Setup - Conditional Color Scheme {% endcomment %}
{% if templateSettings.style_config.colorStyle contains 'colorful' %}
  {% assign headerColor = templateSettings.style_config.color.colorful | ms_get_field: 'header' %}
  {% assign accentColor = templateSettings.style_config.color.colorful | ms_get_field: 'accent' %}
{% else %}
  {% assign headerColor = templateSettings.style_config.color.simple | ms_get_field: 'header' %}
  {% assign accentColor = templateSettings.style_config.color.simple | ms_get_field: 'accent' %}
{% endif %}

{% comment %} Logo and Branding {% endcomment %}
{% assign templateLogo = templateSettings.heading_config.logoUrl | default: logoUrl %}
{% assign logoWidth = templateSettings.template_static_config.logoWidth | times: templateSettings.heading_config.logoSize | divided_by: 100 %}

{% comment %} Dynamic Column Counting {% endcomment %}
{% assign column_count = 1 %}
{% if templateSettings.product_config.isShowProductImage %}
  {% assign column_count = column_count | plus: 1 %}
{% endif %}
{% if templateSettings.product_config.isShowProductQuantity %}
  {% assign column_count = column_count | plus: 1 %}
{% endif %}
{% if templateSettings.product_config.isShowProductPrice %}
  {% assign column_count = column_count | plus: 1 %}
{% endif %}
{% if templateSettings.product_config.isShowProductTotal %}
  {% assign column_count = column_count | plus: 1 %}
{% endif %}

{% comment %} HTML Content {% endcomment %}
<html>
<head>
  <style>
    #{{ pageId }} {
      -webkit-print-color-adjust: exact !important;
      print-color-adjust: exact !important;
      font-family: Arial, sans-serif;
      color: #171717;
      font-size: 12.5px;
    }
    #{{ pageId }} .header {
      background: {{ headerColor }} !important;
      color: #ffffff !important;
      padding: 22px 25px;
      text-align: {{ defaultAlignment }};
      -webkit-print-color-adjust: exact !important;
      print-color-adjust: exact !important;
    }
    #{{ pageId }} .accent-text {
      color: {{ accentColor }} !important;
      font-weight: bold;
    }
  </style>
</head>
<body>
  <div id="{{ pageId }}">
    <div class="header">
      {% if templateLogo %}
        <img src="{{ templateLogo }}" width="{{ logoWidth }}" alt="Logo">
      {% endif %}
      <h1>INVOICE</h1>
    </div>
    
    <table style="width: 100%; margin-top: 20px;">
      <thead>
        <tr>
          <th>Product</th>
          {% if templateSettings.product_config.isShowProductImage %}<th>Image</th>{% endif %}
          {% if templateSettings.product_config.isShowProductQuantity %}<th>Qty</th>{% endif %}
          {% if templateSettings.product_config.isShowProductPrice %}<th>Price</th>{% endif %}
          {% if templateSettings.product_config.isShowProductTotal %}<th>Total</th>{% endif %}
        </tr>
      </thead>
      <tbody>
        {% for item in lineItems %}
          <tr>
            <td>{{ item.title }}</td>
            {% if templateSettings.product_config.isShowProductImage %}
              <td>{{ item.image }}</td>
            {% endif %}
            {% if templateSettings.product_config.isShowProductQuantity %}
              <td>{{ item.quantity }}</td>
            {% endif %}
            {% if templateSettings.product_config.isShowProductPrice %}
              <td>{{ item.price | money }}</td>
            {% endif %}
            {% if templateSettings.product_config.isShowProductTotal %}
              <td>{{ item.total | money }}</td>
            {% endif %}
          </tr>
        {% endfor %}
      </tbody>
    </table>
    
    <div class="total-section">
      <div class="total-row">
        <span>Total:</span>
        <span class="accent-text">{{ total | money }}</span>
      </div>
    </div>
  </div>
</body>
</html>
```

## Example 2: Newday-Template Invoice (Flexible Data-Extraction)

```liquid
{% comment %} Basic Data Setup {% endcomment %}
{% assign total = orderTotal %}
{% assign lineItems = order.lineItems %}

{% comment %} Extract Note Annotations {% endcomment %}
{% assign note_text = order.note | default: order.notes | default: "" %}

{% comment %} Company Info - Multi-level Fallback {% endcomment %}
{% assign razon_social = custom.customer.razon_social.value | default: custom.customer.razon_social | default: custom.razon_social.value | default: custom.razon_social | default: shop.name %}

{% assign rut_empresa = custom.customer.rut_empresa.value | default: custom.customer.rut_empresa | default: custom.rut_empresa.value | default: custom.rut_empresa | default: "" %}

{% comment %} Note Parsing - Extract #ANNOTATION: values {% endcomment %}
{% assign billing_address = "" %}
{% if note_text contains "#ADDR:" %}
  {% assign billing_address = note_text | split: "#ADDR:" | last | split: "#" | first | strip %}
{% endif %}

{% assign special_notes = "" %}
{% if note_text contains "#OBS:" %}
  {% assign special_notes = note_text | split: "#OBS:" | last | split: "#" | first | strip | newline_to_br %}
{% elsif note_text contains "#obs:" %}
  {% assign special_notes = note_text | split: "#obs:" | last | split: "#" | first | strip | newline_to_br %}
{% endif %}

{% comment %} Date Formatting {% endcomment %}
{% assign settingDateTimeFormat = templateSettings.order_config.timeFormat | ms_liquid_date_format %}
{% assign reversedTimezoneOffsetMinutes = 0 | minus: shop.timezoneOffsetMinutes %}

<html>
<head>
  <style>
    body {
      -webkit-print-color-adjust: exact !important;
      print-color-adjust: exact !important;
      font-family: Arial, sans-serif;
      color: #333;
      font-size: 12px;
    }
    .invoice-container {
      max-width: 800px;
      margin: 0 auto;
      padding: 20px;
    }
    .header {
      border-bottom: 2px solid #333;
      padding-bottom: 20px;
      margin-bottom: 20px;
    }
    .company-name {
      font-size: 18px;
      font-weight: bold;
    }
    .section {
      margin-bottom: 20px;
    }
    .section-title {
      font-weight: bold;
      background: #f0f0f0;
      padding: 5px 10px;
      margin-bottom: 10px;
    }
  </style>
</head>
<body>
  <div class="invoice-container">
    <div class="header">
      <div class="company-name">{{ razon_social }}</div>
      {% if rut_empresa %}
        <div>RUT: {{ rut_empresa }}</div>
      {% endif %}
    </div>

    <div class="section">
      <div class="section-title">INVOICE DETAILS</div>
      <div>Order #: {{ order.name }}</div>
      <div>Date: {{ 'now' | date: "%d/%m/%Y", reversedTimezoneOffsetMinutes }}</div>
    </div>

    {% if billing_address %}
      <div class="section">
        <div class="section-title">BILLING ADDRESS</div>
        <div>{{ billing_address }}</div>
      </div>
    {% endif %}

    <div class="section">
      <div class="section-title">ITEMS</div>
      <table style="width: 100%; border-collapse: collapse;">
        <thead>
          <tr style="border-bottom: 1px solid #ccc;">
            <th style="text-align: left;">Product</th>
            <th style="text-align: right;">Qty</th>
            <th style="text-align: right;">Price</th>
            <th style="text-align: right;">Total</th>
          </tr>
        </thead>
        <tbody>
          {% for item in lineItems %}
            <tr style="border-bottom: 1px solid #eee;">
              <td>{{ item.title }}</td>
              <td style="text-align: right;">{{ item.quantity }}</td>
              <td style="text-align: right;">{{ item.price | money }}</td>
              <td style="text-align: right;">{{ item.total | money }}</td>
            </tr>
          {% endfor %}
        </tbody>
      </table>
    </div>

    <div class="section">
      <div style="font-size: 14px; font-weight: bold; text-align: right;">
        Total: {{ total | money }}
      </div>
    </div>

    {% if special_notes %}
      <div class="section">
        <div class="section-title">SPECIAL NOTES</div>
        <div>{{ special_notes }}</div>
      </div>
    {% endif %}
  </div>
</body>
</html>
```

## Example 3: Hybrid Template (Combining Both Patterns)

```liquid
{% comment %} Setup: Use v2-template settings, but add newday-style fallbacks {% endcomment %}
{% assign total = orderTotal %}
{% assign lineItems = invoice.lineItems | default: order.lineItems %}
{% assign note_text = order.note | default: order.notes | default: "" %}

{% comment %} Get company info with fallback chain {% endcomment %}
{% assign companyName = templateSettings.heading_config.companyName | default: custom.company.name | default: shop.name %}

{% comment %} Parse custom note field if template setting not available {% endcomment %}
{% if templateSettings.template_static_config.customNotes == blank %}
  {% if note_text contains "#CUSTOM:" %}
    {% assign customNotes = note_text | split: "#CUSTOM:" | last | split: "#" | first | strip %}
  {% endif %}
{% else %}
  {% assign customNotes = templateSettings.template_static_config.customNotes %}
{% endif %}

{% comment %} Color handling with fallback {% endcomment %}
{% assign primaryColor = templateSettings.style_config.primaryColor | default: '#333333' %}

<div style="color: {{ primaryColor }};">
  <h1>{{ companyName }}</h1>
  {% if customNotes %}
    <p>{{ customNotes }}</p>
  {% endif %}
</div>
```

## Quick Reference: Data Extraction Patterns

### v2-Template Pattern
```liquid
{% assign value = templateSettings.section.subsection.fieldName %}
{% assign withDefault = templateSettings.section.field | default: 'fallback' %}
{% assign computed = value | ms_filter: param %}
{% assign multiplied = value | times: multiplier | divided_by: divisor %}
```

### Newday-Template Pattern
```liquid
{% assign value = custom.field.value | default: custom.field %}
{% assign parseNote = note_text | split: "#KEY:" | last | split: "#" | first | strip %}
{% assign fallback = primary | default: secondary | default: tertiary %}
{% assign multiLevel = custom.a.b.value | default: custom.a.b | default: custom.c %}
```

## Testing Checklist

- [ ] Data displays correctly with all settings enabled
- [ ] Data displays with minimal settings enabled
- [ ] Null/blank values don't break layout
- [ ] Print preview looks correct
- [ ] Colors print exactly as configured
- [ ] Notes parsing works with various annotation formats
- [ ] Date/time formats respect timezone
- [ ] Logo displays at correct width
- [ ] Tables don't overflow on print
- [ ] Works without custom metadata fields
