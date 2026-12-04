# BankBuddy Dashboard design briefs

Use a 390 × 844 px reference frame for all three mockups. Reserve 24 px at the top and bottom for system safe areas. Keep the same content and selection in each frame so the styling is directly comparable. Show `BankBuddy` and `+ Add`, then the month options `Oct`, `Nov`, and `Dec` with `Nov` selected. In reading order, the cards show Allowance `$100.00`, Reimbursements `$48.50`, Outgoing `−$76.40`, and Nett Cashflow `+$72.10`. The bottom bar shows Summary, Balance, Heatmap, and Categories, with Summary selected.

All measurements are in px. Use Inter throughout. Type tables give font size and line height in that order. Align card labels to the top and values to the bottom of their respective insets so both rows have consistent baselines. Use tabular figures where the Inter build exposes them. Keep currency symbols and signs attached to their values. If a longer amount exceeds its text box, reduce the value to 24 px. If it still overflows, wrap it after a thousands separator and grow both cards in that row to keep the complete amount visible. Use only the specified primitives. Glyph coordinates start at the top left of the glyph box, and rotated bar dimensions refer to the shape before rotation. Anchor the bottom edge of each bar's content area immediately above the bottom safe area, extend its fill to the bottom of the frame, and make all four tab targets equal width.

---

## 1. Premium Fintech Dark

### Palette

| Role | Hex | Application |
| --- | --- | --- |
| Background | `#0D0D0D` | Full canvas |
| Card surface | `#1A1919` | Three standard cards and bottom bar |
| Card upper layer | `#242222` | Inset upper plane on standard cards |
| Cashflow surface / upper layer | `#241B18` / `#30221D` | Nett Cashflow only |
| Border / cashflow border | `#393433` / `#75472D` | 1 px inside card strokes |
| Primary / secondary text | `#F8F4F1` / `#B9B2AF` | Main values and wordmark / card labels and inactive controls |
| Accent / text on accent | `#FF6B00` / `#201005` | Add button, active nav glyph, selected month outline / Add label and plus |
| Selection surface / text | `#352318` / `#FFD3B5` | Selected month and selected navigation text |
| Positive / negative | `#8FF0BF` / `#FF9891` | Signed Nett Cashflow value on either cashflow layer |

### Typography and layout

| Role | Size / line height | Weight |
| --- | --- | --- |
| Wordmark | 24 / 28 | Bold, −0.6 tracking |
| Metric label | 12 / 16 | Medium |
| Standard metric value | 28 / 34 | Bold, −0.8 tracking |
| Nett Cashflow value | 32 / 38 | Bold, −1 tracking |
| Inactive / active month | 13 / 18 | Regular / SemiBold |
| Inactive / active nav | 11 / 14 | Medium / SemiBold |
| Add label | 13 / 18 | SemiBold |

Use 20 px page padding, a 48 px header row starting at y=36, and an 88 × 44 Add button with a 14 px radius. Leave 24 px from header to switcher and from switcher to cards. The three equal-width pills are 44 px tall, 8 px apart, with a 22 px radius. The two columns are each 169 px wide with a 12 px gap in both axes. Each card is 132 px tall with a 20 px radius and 16 px padding. Place the 72 px bottom bar at y=748 with a 1 px top rule in the border color. Align nav glyphs 15 px below the rule and leave 4 px to the labels.

### Card depth

Use both the inside border and a `#000000` shadow at 55%, x=0, y=8, blur=20, spread=0. Clip an upper-plane rectangle to each card, inset it 1 px from the left, right, and top, and make it 51 px tall. Add a 1 px top reflection inset 16 px from either side and 2 px from the top, in `#FFFFFF` at 12%. End the upper plane below the label and above the value. The cool upper plane and tight reflection approximate glass with solid fills, while the shadow separates each card from the black canvas. Use the warmer border and planes for Nett Cashflow. Keep Allowance, Reimbursements, and Outgoing neutral, with the outgoing minus sign visible.

### Control states and navigation

- Inactive months use the page fill, a 1 px border, and secondary text. The selected month combines the selection fill, 1 px accent border, and SemiBold selection text.
- The Add button uses accent fill and a 2 px inside bottom line in `#C64E00`. Build its plus from two 2 px bars crossing in a 12 px square, 6 px before the word Add. On press, use `#EC6200`, remove the bottom line, and move the content down 1 px.
- Center each 20 × 20 glyph above its label. Use secondary text color for idle glyphs and labels. For the selected tab, use an accent glyph on a centered 44 × 28 selection pill with 10 px radius, switch the label to the selection text color, and add a centered 18 × 2 accent line at the top of the bar.

| Destination | Construction inside the 20 × 20 box |
| --- | --- |
| Summary | Center a 16 × 14 rounded rectangular outline with a 2 px stroke and 3 px radius. Put two 2 px horizontal bars, 8 px and 5 px wide, inside it, aligned left and 3 px apart. |
| Balance | Join three 2 px thick rotated rectangles along points (2,14), (7,9), (11,12), and (17,5). Cap the last point with a 4 px circle. |
| Heatmap | Center a 3 × 3 matrix of 4 px squares with 2 px gaps and 1 px radii. Use 45% opacity on the four corners, 70% on the edge centers, and 100% at the center. |
| Categories | Center two 5 × 16 vertical rounded rectangles with a 2 px gap. Split the right column into 5 × 6 and 5 × 8 blocks with a 2 px gap. Use 1 px radii. |

The narrow reflections, recessed orange month selection, and warmer cashflow card give the dark surfaces different depths and make the cashflow amount the first thing the eye lands on.

---

## 2. Warm & Personal

### Palette

| Role | Hex | Application |
| --- | --- | --- |
| Background | `#F5E9DB` | Full canvas |
| Card surface | `#FFFDF8` | Standard cards and bottom bar |
| Cashflow surface | `#FBE5D8` | Nett Cashflow card |
| Border / cashflow border | `#DDC8B8` / `#DCAB95` | Card strokes and bottom bar divider |
| Primary / secondary text | `#31221C` / `#6B5047` | Main values and wordmark / labels and inactive controls |
| Accent / text on accent | `#A44231` / `#FFFFFF` | Add button and selected marks / Add label and plus |
| Selection surface / text | `#F8DED2` / `#782E24` | Active month and tab selection |
| Positive / negative | `#286044` / `#A13731` | Signed Nett Cashflow value |

### Typography and layout

| Role | Size / line height | Weight |
| --- | --- | --- |
| Wordmark | 26 / 32 | Bold, −0.7 tracking |
| Metric label | 13 / 18 | Medium |
| Standard metric value | 29 / 36 | SemiBold, −0.8 tracking |
| Nett Cashflow value | 32 / 38 | Bold, −0.9 tracking |
| Inactive / active month | 14 / 20 | Medium / Bold |
| Inactive / active nav | 11 / 15 | Medium / Bold |
| Add label | 14 / 20 | SemiBold |

Use 20 px page padding and a 48 px header row starting at y=40. Wrap Add in a 90 × 44 capsule with a 22 px radius. Leave 22 px to the switcher and 26 px from switcher to cards. Use three equal 44 px pills with a 22 px radius and 8 px gaps. Set both card gaps to 14 px, yielding two 168 px cards per row. Cards are 138 px tall with 24 px corners and 16 px padding. Pin a 72 px bottom bar at y=748. Give its upper corners a 24 px radius and trace the top and upper curves with a 1 px border. Start nav glyphs 14 px from the top and leave 5 px before labels.

### Card depth

Use both a 1 px inside border and a `#74452D` shadow at 14%, x=0, y=5, blur=14, spread=0. The soft ochre shadow and thin edge make the ivory cards look like paper laid over the cream background. Let the peach cashflow card carry the only saturated card surface. Add a 3 × 16 terracotta bar with fully rounded ends at its top left, just inside the 16 px padding, and indent that label by 9 px to clear it. Align the value to the regular card inset. Keep the other three amounts in primary text and retain the minus sign on Outgoing.

### Control states and navigation

- Inactive months use the card fill, secondary text, and a 1 px border. The selected month uses the selection fill, a 1 px accent outline, and Bold selection text. Place a 5 px accent dot 6 px left of the month name and center the pair as a unit.
- Fill Add with accent and build the plus from two rounded 2 px bars crossing in a 12 px square, 6 px left of the label. On press, use `#8D3527` and lower the content 1 px.
- Center each 20 × 20 glyph above its label. Inactive items use secondary color. The selected item uses an accent glyph over a centered 38 × 28 selection capsule and a Bold selection-color label.

| Destination | Construction inside the 20 × 20 box |
| --- | --- |
| Summary | Center a 15 × 13 rounded rectangle with a 2 px outline and 4 px radius. Inside it, place a 3 px dot beside a rounded 5 × 2 bar. |
| Balance | Center three 4 px wide capsules with heights 7, 11, and 16 px. Space them 2 px apart and align their bottom edges. |
| Heatmap | Center four circles on a 2 × 2 grid with 8 px between centers in each direction. Use diameters 4, 5, 5, and 7 px in reading order. |
| Categories | Stack two centered 15 × 5 capsules 3 px apart. Cut a 2 px circular hole near the left end of the upper capsule and near the right end of the lower one by overlaying circles in the underlying fill. |

The ivory card edges and low ochre shadows create the feel of layered paper, while the peach cashflow card, rounded glyphs, and dot-marked month give the dashboard a warmer character.

---

## 3. Minimal Data-First

### Palette

| Role | Hex | Application |
| --- | --- | --- |
| Background / nav surface | `#FAFAF9` | Full canvas and bottom bar |
| Card surface | `#FFFFFF` | Standard cards and selected month |
| Grouped / cashflow surface | `#F1F2F2` | Month rail and Nett Cashflow card |
| Border / cashflow border | `#D9DCDD` / `#B8BEC2` | Interior strokes and bottom hairline |
| Primary / secondary text | `#17191B` / `#555C65` | Values and wordmark / labels and inactive controls |
| Accent / text on accent | `#174CB3` / `#FFFFFF` | Add fill and selection marks / Add label and plus |
| Positive / negative | `#256341` / `#A33331` | Optional signed cashflow color for states that call for sign emphasis |

### Typography and layout

| Role | Size / line height | Weight |
| --- | --- | --- |
| Wordmark | 22 / 28 | SemiBold, −0.5 tracking |
| Metric label | 12 / 16 | Medium, +0.2 tracking |
| Standard metric value | 30 / 36 | SemiBold, −1 tracking |
| Nett Cashflow value | 34 / 40 | Bold, −1.2 tracking |
| Inactive / active month | 13 / 18 | Regular / SemiBold |
| Inactive / active nav | 11 / 14 | Regular / SemiBold |
| Add label | 13 / 18 | SemiBold |

Use 24 px page padding and a 48 px header row starting at y=44. Add is 82 × 44 with a 10 px radius. Leave 28 px from header to switcher and 32 px from switcher to cards. Make the switcher a 52 px high rail with 4 px padding, 4 px gaps, and 14 px outer corners. Its three equal 44 px high pills have 10 px corners. Use two 163 px columns and 16 px gaps in both axes. Cards are 126 px tall with a 12 px radius and 14 px inset. Pin a 68 px bottom bar at y=752 and draw its 1 px top rule between the page margins. Start glyphs 13 px below the top and leave 5 px to the labels.

### Card depth

Use border-only depth with a 1 px inside border and no shadow. The border defines a precise reading area for each amount. Use the grouped fill and stronger border on Nett Cashflow, and add a 2 px rule in primary text, inset 14 px horizontally and positioned 10 px below the top edge. Lower that label by 7 px and preserve the shared value baseline. Render all four example amounts in primary text and let their signs convey direction. Reserve the semantic colors for signed cashflow states that require extra emphasis, keeping the example composition to a single chromatic accent.

### Control states and navigation

- Inactive months sit directly on the neutral rail in secondary text. The selected month uses the white fill, a 1 px accent outline, and SemiBold accent text.
- Add uses the blue fill and white content. Build the plus with two square-ended 2 px bars in a 10 px square, with 6 px to the label. Pressed fill is `#103C94`.
- Center each glyph in a 20 × 20 box. Use secondary color for inactive glyphs and labels. Use accent for the selected glyph and SemiBold label, then add a centered 24 × 2 accent line immediately below the bar's top rule.

| Destination | Construction inside the 20 × 20 box |
| --- | --- |
| Summary | Center a 14 × 14 square with a 1.5 px outline. Set two horizontal 1.5 px rules inside, one 8 px and one 5 px long, left-aligned and 3 px apart. |
| Balance | Draw a 16 × 1.5 horizontal reference line 15 px from the top. Add three 2 px wide columns rising 4, 7, and 11 px from the line, with 3 px gaps. |
| Heatmap | Center a 3 × 3 matrix of sharp 4 px squares with 2 px gaps. Fill the center and upper-right cells and give the other seven a 1 px outline. |
| Categories | Stack three 2 × 2 squares on a 5 px vertical pitch. For each square, place a 1.5 px rule 3 px to its right, with lengths 10, 7, and 8 px from top to bottom. Center the combined shape. |

Aligned large figures, generous outer space, and the ruled cashflow card establish hierarchy through the data, with blue reserved for available actions and the current selection.
