# Template Builder - Liquid Template Development

When the user wants to:
- Create or modify Liquid templates for e-commerce documents (invoices, packing slips, receipts)
- Generate new templates based on existing patterns
- Refactor or optimize template code
- Combine features from v2-template and newday-template patterns
- Debug template rendering issues
- Add new features to existing templates

Use this skill to leverage two proven template patterns:

## Quick Decision Tree

**Choose v2-Template if:**
- Extensive customization via configuration UI needed
- Multiple color schemes or styling options
- Dynamic show/hide of fields based on settings
- Professional appearance with precise control
- Configuration object available (`templateSettings`)

**Choose Newday-Template if:**
- Flexible field resolution needed (multiple naming conventions)
- Note-based data extraction required
- Graceful fallbacks for missing fields important
- Custom metadata fields with multiple naming variations
- Simpler, more maintainable code preferred

## Common Tasks

### Generate New Template
1. Analyze requirements (customization vs flexibility)
2. Choose pattern (v2 or newday)
3. Set up data variables and assignments
4. Configure date/time handling
5. Add styling and layout
6. Implement product table
7. Add totals and footer
8. Test with sample data

### Refactor Existing Template
1. Identify current pattern used
2. Extract common variable assignments
3. Simplify color configuration
4. Consolidate fallback logic
5. Test output matches original
6. Document any behavior changes

### Combine Both Patterns
1. Use v2-template for primary structure and settings
2. Add newday-style fallback chains for robustness
3. Implement note parsing for additional data
4. Use custom metadata with graceful degradation

### Fix Template Issues
- Missing fields: Add default values and fallbacks
- Print color issues: Verify `-webkit-print-color-adjust` and `print-color-adjust`
- Layout problems: Check column counting logic and table structure
- Date formatting: Verify timezone offset and date filter
- Note parsing: Check annotation format and split logic

## Key Patterns to Remember

**Print Color Fix:**
```liquid
-webkit-print-color-adjust: exact !important;
print-color-adjust: exact !important;
color-adjust: exact !important;
```

**Date with Timezone:**
```liquid
{% assign reversedTimezoneOffsetMinutes = 0 | minus: shop.timezoneOffsetMinutes %}
{{ orderDate | date: "%m/%d/%Y", reversedTimezoneOffsetMinutes }}
```

**Multi-level Fallback:**
```liquid
{% assign field = primary.value | default: primary | default: secondary.value | default: secondary | default: tertiary %}
```

**Dynamic Column Counting:**
```liquid
{% assign count = 1 %}
{% if condition %}{% assign count = count | plus: 1 %}{% endif %}
```

**Note Parsing:**
```liquid
{% if note_text contains "#TAG:" %}
  {% assign value = note_text | split: "#TAG:" | last | split: "#" | first | strip %}
{% endif %}
```

**Conditional Colors:**
```liquid
{% if templateSettings.style contains 'colorful' %}
  {% assign color = templateSettings.color.colorful | ms_get_field: key %}
{% else %}
  {% assign color = templateSettings.color.simple | ms_get_field: key %}
{% endif %}
```

## Files in This Skill

1. **template-generator.md** - Complete reference of both patterns
2. **template-examples.md** - Runnable code examples
3. **template-builder.md** - This file, task guidance

## Common Commands

When asked to create a template:
```
User: Create an invoice template for [company]
→ Analyze requirements
→ Choose pattern
→ Use template-examples.md as base
→ Customize for specific needs
```

When asked to fix a template:
```
User: This field isn't showing up in the template
→ Find the field reference
→ Check assignment chain
→ Add debug defaults
→ Verify fallback logic
```

When asked to combine patterns:
```
User: Can we have configuration options but also flexible fields?
→ Start with v2-template structure
→ Add newday-style fallback chains
→ Implement note parsing for extras
→ Test robustness with missing data
```

## Testing Output

Always verify:
1. ✅ Sample data renders without errors
2. ✅ Missing fields show defaults (not blank)
3. ✅ Print preview preserves colors
4. ✅ Tables don't overflow
5. ✅ Date formats are correct
6. ✅ Logo displays at right size
7. ✅ Alignment is consistent
8. ✅ All configured options work

## Common Custom Filters

- `ms_liquid_date_format` - Format dates from settings
- `ms_get_field` - Get nested field from object
- `money` - Format as currency
- `newline_to_br` - Convert newlines to `<br>` tags
- Custom shop filters may vary by platform

When filter is unknown, check existing templates or ask for documentation.
