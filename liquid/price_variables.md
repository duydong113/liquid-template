# List of Variables Containing "price" 

Below is the list of all variables, configuration settings, and labels containing the keyword `price` found across the Liquid template files in the project.
---

### Display Configuration Flags
- `templateSettings.product_config.isShowProductUnitPrice` (Show product unit price)
- `templateSettings.product_config.isShowProductPrice` (Show product price)
- `templateSettings.product_config.isShowProductPriceExcludeTax` (Show price excluding tax)
- `templateSettings.product_config.isShowProductCompareAtPrice` (Show product compare-at price)
- `templateSettings.product_config.isShowProductCompareAtPriceStrikethrough` (Show product compare-at price with strikethrough)

### Line Item Prices
- `item.compareAtPrice` (Compare-at price before discount)
- `item.priceExcludeTax` (Product price excluding tax)
- `item.discountedUnitPriceExcludeTaxValueNumber` (Discounted unit price excluding tax - numeric value)

### Translation Labels
- `label.lineItems.compareAtPriceLabel` (Label for the compare-at price column)
- `label.lineItems.priceExcludeTaxLabel` (Label for the price excluding tax column)

---

- `lineItem.unitPrice` (Product line item unit price)
---
### Adjusted Prices
- `adjusted_item_price`
- `adjusted_line_price`
- `adjusted_line_option_price`

### Variant Unit Price
- `line_item.variant.unit_price`
- `line_item.variant.unit_price_measurement`
- `line_item.variant.unit_price_measurement.reference_unit`
- `line_item.variant.unit_price_measurement.reference_value`

### Original / Compare-at Price
- `original_item.price`
- `original_item.final_line_price`
- `original_item.original_line_price`
- `original_item.variant.compare_at_price`
- `original_item2.price`
- `original_item2.final_line_price`

### Shipping, Tax & Total Price
- `shipping_method.price`
- `shipping_method_price`
- `subtotal_price`
- `tax_line.price`
- `total_price`

--

- `discount_value_price`
- `discounted_shipping_price`
- `final_line_price`  
- `line.final_line_price`
- `line.original_line_price`
- `original_line_price`
- `shipping_price`
- `subtotal_price`
- `tax_price`
- `total_price`

---

Below are some common price attributes found in other invoice/receipt files in the workspace:

- **Unit Price & Compare-at Price:**
  * `item.unitPrice`
  * `item.compareAtPrice`
  * `compareAtPriceClean`
  * `unitPriceClean`
- **Table Column Labels:**
  * `label.lineItems.priceLabel`
  * `label.lineItems.unitPriceLabel`
  * `label.lineItems.compareAtPriceLabel`
  * `label.lineItems.priceExcludeTaxLabel`
- **Tax & Shipping:**
  * `shipping_price_excl_tax`
  * `tax_line.priceSet.shopMoney.amount`
