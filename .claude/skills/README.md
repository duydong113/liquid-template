# Template Builder Skill Set

A comprehensive skill set for creating and maintaining Liquid templates for e-commerce documents (invoices, packing slips, receipts, etc.) based on two proven patterns: **v2-template** (configuration-driven) and **newday-template** (flexible data-extraction).

## 📚 Files in This Skill Set

1. **template-builder.md** - Main task guidance and quick decision tree
2. **template-generator.md** - Complete reference of both patterns and structure
3. **template-examples.md** - Runnable code examples for each pattern
4. **TEMPLATE-CHEATSHEET.md** - Quick reference guide for common tasks
5. **README.md** - This file
6. **ms-order-printer-app/SKILL.md** - Real Claude Code skill (`ms-order-printer-app`): product knowledge of the MS Order Printer app (screens, settings, plans, FAQ, CS flow)

## 🎯 When to Use This Skill

Ask Claude to use this skill when you need to:
- Create a new Liquid template for an invoice, packing slip, or receipt
- Modify or refactor an existing template
- Fix template rendering issues
- Add features to existing templates
- Generate templates based on existing patterns
- Combine features from both pattern types

## 🚀 Quick Start

### Ask Claude to create a template:
```
Please create an invoice template for [company name] using the v2-template pattern.
```

### Ask Claude to fix a template issue:
```
This field isn't showing in my template. Can you help debug it?
```

### Ask for pattern recommendations:
```
Should I use v2-template or newday-template for this? I need [requirements]
```

### Ask to combine patterns:
```
Can I have the customization of v2-template with the flexibility of newday-template?
```

## 📋 Two Template Patterns

### v2-Template (Configuration-Driven)
**Perfect for:** Highly customizable templates with UI configuration options
- Configuration via `templateSettings` object
- Dynamic show/hide fields
- Multiple color schemes
- Bootstrap CSS framework
- Professional appearance

**Key features:**
- `templateSettings.product_config.*`
- `templateSettings.style_config.*`
- Dynamic column counting
- Custom filters: `ms_get_field`, `ms_liquid_date_format`

**Example use:** Invoice with "simple" and "colorful" themes, configurable columns

### Newday-Template (Flexible Data-Extraction)
**Perfect for:** Flexible templates that work with varied data sources
- Multi-level field fallbacks
- Note-based data extraction
- Multiple naming convention support
- Graceful degradation when data missing
- Simpler, more maintainable code

**Key features:**
- Fallback chains: `primary | default: secondary | default: tertiary`
- Note parsing with annotations: `#ANNOTATION:`
- Flexible field resolution
- Works without metadata

**Example use:** Invoice that handles multiple naming conventions and custom notes

## 💡 How to Use These Files

### For Creating a New Template:
1. Read **template-builder.md** → choose your pattern
2. Copy example from **template-examples.md** → matching your pattern
3. Customize for your needs
4. Refer to **TEMPLATE-CHEATSHEET.md** for quick fixes

### For Understanding Patterns:
1. Check **template-generator.md** → comprehensive reference
2. See **template-examples.md** → concrete implementations
3. Use **TEMPLATE-CHEATSHEET.md** → quick lookup

### For Troubleshooting:
1. Check **TEMPLATE-CHEATSHEET.md** → "Quick Fixes" section
2. Review **template-generator.md** → pattern details
3. Compare with examples in **template-examples.md**

## 🔧 Common Tasks

### Create a New Invoice Template
```
Ask Claude: "Create an invoice template for [company] using [v2 or newday] pattern"
Claude will:
1. Choose pattern based on your needs
2. Set up data variables
3. Configure styling
4. Build product table
5. Add totals and footer
6. Provide working template
```

### Fix a Missing Field
```
Ask Claude: "This field isn't showing - can you debug it?"
Claude will:
1. Find the field reference
2. Check the assignment chain
3. Add proper defaults
4. Verify fallback logic
```

### Combine Both Patterns
```
Ask Claude: "Can I have both configuration options and flexible fields?"
Claude will:
1. Use v2-template structure
2. Add newday-style fallbacks
3. Implement note parsing
4. Test robustness
```

### Migrate Between Patterns
```
Ask Claude: "Convert this v2-template to newday pattern"
Claude will:
1. Analyze current template
2. Extract assignments
3. Convert to newday style
4. Test output matches
```

## 📚 Template Structure Components

Every template includes these sections:

1. **Data Variable Setup** - Initialize core variables
2. **Date/Time Handling** - Timezone-aware date formatting
3. **Color Configuration** - v2 pattern: conditional colors; Newday: custom values
4. **Logo & Branding** - Company identity setup
5. **Product Table** - Item list with dynamic columns
6. **Totals** - Order subtotal, tax, total
7. **Footer** - Additional notes or information

## ✅ Checklist for Creating Templates

- [ ] Data displays with all settings enabled
- [ ] Data displays with minimal settings
- [ ] Null/blank values handled gracefully
- [ ] Print preview preserves colors
- [ ] Colors use `-webkit-print-color-adjust: exact !important;`
- [ ] Date/time respects timezone offset
- [ ] Logo displays at correct width
- [ ] Tables don't overflow on page
- [ ] Works without custom metadata (fallback chain)
- [ ] Note parsing handles various formats

## 🎨 Key Code Patterns

### Print Color Fix
```liquid
-webkit-print-color-adjust: exact !important;
print-color-adjust: exact !important;
```

### Multi-Level Fallback (Newday)
```liquid
{% assign field = primary.value | default: primary | default: secondary %}
```

### Dynamic Color Selection (v2)
```liquid
{% if templateSettings.style contains 'colorful' %}
  {% assign color = colorful_scheme | ms_get_field: key %}
{% else %}
  {% assign color = simple_scheme | ms_get_field: key %}
{% endif %}
```

### Note Parsing
```liquid
{% if note_text contains "#TAG:" %}
  {% assign value = note_text | split: "#TAG:" | last | split: "#" | first | strip %}
{% endif %}
```

### Timezone-Aware Date
```liquid
{% assign offset = 0 | minus: shop.timezoneOffsetMinutes %}
{{ date | date: "%m/%d/%Y", offset }}
```

## 🐛 Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| Colors don't print | Check for `-webkit-print-color-adjust: exact !important;` |
| Date shows wrong timezone | Use timezone offset calculation |
| Field shows blank | Add `\| default: 'value'` to assignment |
| Table overflows page | Set `width: 100%` and font-size appropriately |
| Logo too big/small | Adjust logoSize multiplier in settings |
| Note parsing fails | Verify exact `#ANNOTATION:` format in notes |

## 📖 Reference Documentation

### Essential Filters
- `money` - Format currency
- `date` - Format dates
- `ms_get_field` - Access nested objects
- `split` / `first` / `last` - String manipulation
- `default` - Fallback values
- `plus` / `times` / `divided_by` - Math operations

### Variable Naming Conventions
- Configuration: `templateSettings.*`
- Metadata: `custom.*`
- Order data: `order.*`, `invoice.*`
- Shop data: `shop.*`
- Labels: `label.*`

## 🤝 Integration with Claude

This skill automatically loads when you ask Claude about:
- Creating Liquid templates
- Modifying invoice/packing slip templates
- Template debugging
- Template optimization
- Template pattern questions

Claude will automatically reference the appropriate files from this skill set.

## 📝 File Details

### template-builder.md (800 lines)
- Task guidance and workflow
- Decision tree for pattern selection
- Common task procedures
- Testing checklist
- Commands quick reference

### template-generator.md (400 lines)
- Complete v2-template pattern reference
- Complete newday-template pattern reference
- Template structure components
- Common print styles
- Key filters and functions
- Common gotchas

### template-examples.md (500 lines)
- Full v2-template invoice example
- Full newday-template invoice example
- Hybrid template combining both patterns
- Quick reference for data extraction patterns
- Testing checklist

### TEMPLATE-CHEATSHEET.md (300 lines)
- Pattern selection table
- 10 essential code blocks
- Filter reference table
- Quick fixes reference
- File structure overview

## 🎓 Learning Path

1. **Start here**: Read TEMPLATE-CHEATSHEET.md (5 min)
2. **Choose pattern**: Use decision tree in template-builder.md (10 min)
3. **Copy example**: Find matching example in template-examples.md (5 min)
4. **Customize**: Modify for your needs (varies)
5. **Debug**: Refer to template-generator.md as needed

## 💬 Getting Help

- **Quick lookup**: Use TEMPLATE-CHEATSHEET.md
- **Deep dive**: Read template-generator.md
- **Working example**: Copy from template-examples.md
- **Workflow help**: Follow procedures in template-builder.md
- **Ask Claude**: "Create a template that [does something]"

---

**Created for:** Template development and maintenance  
**Updated:** 2024  
**Version:** 1.0
