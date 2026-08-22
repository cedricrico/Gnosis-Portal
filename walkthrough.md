# Walkthrough: Admin Side Design System Alignment for Records Module

The **Records side** module (`Records side/`) has been updated to follow the exact visual aesthetic, color tokens, layout hierarchy, and dark mode defaults of the **Admin side**.

## Key Design Alignments Applied

### 1. 🎨 Color Tokens & Dark Mode Default
- Default theme set to **Dark Mode** (`--bg-main: #0b0f19`, `--sidebar-bg: #111827`, `--card-bg: #1f2937`, `--card-border: #2e3748`, `--gold: #c9992c`).
- Full support for **Light Mode** toggle (`[data-theme="light"]`) with `--bg-main: #fdfaf5`, `--sidebar-bg: #f5f0e8`, and `#ffffff` cards.

### 2. 🏛️ Sidebar & Topbar Shell
- Fixed left sidebar navigation (`width: 260px`, `background: #111827`, brand header with logo, section headers, active item indicator `border-left: 3px solid #c9992c`, gold glow).
- Topbar header (`height: 60px`, `background: #111827`, pill search inputs with gold focus rings, theme toggle switcher).

### 3. 📊 Cards, Data Tables & Modals
- Card surfaces (`background: #1f2937`, `border: 1px solid #2e3748`, `box-shadow: 0 4px 20px rgba(0, 0, 0, 0.35)`).
- Data table headers (`background: #111827`, `color: #9ca3af`, uppercase 0.65rem letter-spacing) and row hover highlights (`rgba(255, 255, 255, 0.03)`).
- Glassmorphic modal backdrops (`rgba(11, 15, 25, 0.8)` with backdrop blur).

---

## Verified Pages

All 6 Records side sub-pages inherit the updated stylesheet:
1. [`records-dashboard.html`](file:///c:/Users/neilp/OneDrive/Desktop/New%20folder/Records%20side/records-dashboard.html)
2. [`records-permanent.html`](file:///c:/Users/neilp/OneDrive/Desktop/New%20folder/Records%20side/records-permanent.html)
3. [`records-issuance.html`](file:///c:/Users/neilp/OneDrive/Desktop/New%20folder/Records%20side/records-issuance.html)
4. [`records-graduation.html`](file:///c:/Users/neilp/OneDrive/Desktop/New%20folder/Records%20side/records-graduation.html)
5. [`records-registration.html`](file:///c:/Users/neilp/OneDrive/Desktop/New%20folder/Records%20side/records-registration.html)
6. [`records-privacy.html`](file:///c:/Users/neilp/OneDrive/Desktop/New%20folder/Records%20side/records-privacy.html)
