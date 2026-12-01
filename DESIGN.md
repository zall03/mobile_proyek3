# Design System Dapur Cerdas

Sistem desain aplikasi pendamping dapur maternal untuk ibu Indonesia, berfokus pada panduan nutrisi, pelacakan 1000 Hari Pertama Kehidupan (HPK), dan kearifan pangan lokal.

## Design Direction

**Dial**: ENERGY 2 / RHYTHM 2 / MOTION 1

- **ENERGY 2 (Balanced)**: Desain yang hangat dan ramah namun tetap profesional. Hero band gradien hijau tua memberikan kepercayaan, sementara typeface Playfair Display menambahkan kehangatan editorial. Tidak sterile seperti Linear (ENERGY 1), tetapi juga tidak over-decorated seperti Awwwards (ENERGY 3).

- **RHYTHM 2 (Consistent with breaks)**: Komposisi section bervariasi untuk mencegah monoton. Hero band dengan gradien, HPK strip flat putih dengan border, fridge alert dengan subtle shadow, AI banner dengan mint tint. Layout tetap konsisten tetapi dengan variasi visual yang cukup untuk mempertahankan interest.

- **MOTION 1 (Hover states only)**: Animasi minimal dan purposeful. Hanya loading indicators, expand/collapse affordances, dan selection feedback. Tidak ada scroll-reveal, parallax, atau choreography kompleks yang mengganggu focus pada konten nutrisi.

## Palette

### Primary (Forest Green)
Brand color yang mencerminkan kesegaran, pertanian, dan pedoman gizi nasional.

- **Primary Dark** `#176B2C`: Warna utama untuk teks heading, button primary, dan elemen penting
- **Primary Deep** `#0F3D1E`: Gradien hero band, background emphasis
- **Primary Light** `#2F9E4F`: Hover states, progress indicators

### Accent (Warm Amber)
Digunakan sangat selektif hanya untuk action states dan call-to-action kritis.

- **Accent Orange** `#F79500`: FAB "Buat Resep AI", HPK progress bar, action emphasis
- **Accent Orange Background** `#FFF7ED`: Alert backgrounds
- **Accent Orange Text** `#A46A00`: Warning text

### Neutral
Warna dasar untuk background, teks, dan borders.

- **Card White** `#FFFFFF`: Card backgrounds, modal surfaces
- **Background Gradient Start** `#F2F9F2`: Soft mint, page background start
- **Background Gradient End** `#FFFFFF`: Page background end (seamless ke card white)
- **Ink** `#202833`: Primary text color
- **Text Grey** `#68747D`: Secondary text, muted labels
- **Border** `#E2EBE2`: Subtle borders, dividers

## Typography

### Display: Playfair Display
Digunakan untuk warm editorial greeting dan emphasis titles. Menciptakan personality yang approachable dan maternal.

**Usage:**
- Hero greeting: "Halo, [userName]!"
- Section titles dengan emotional weight
- Profile names, child names di cards

**Weights:** 700 (Bold), 800 (Extra Bold)

### Body: Plus Jakarta Sans
Sans-serif modern yang sangat readable untuk forms, body text, labels, dan UI controls.

**Usage:**
- Body text, descriptions
- Form labels dan inputs
- Button labels
- Navigation items
- Data displays, statistics

**Weights:** 400 (Regular), 500 (Medium), 600 (Semi Bold), 700 (Bold), 800 (Extra Bold)

## Radius Scale

Hierarchy radius untuk membedakan element importance dan interactivity.

- **28px**: Hero band (bottom corners only)
- **18-20px**: Cards, banners, major containers
- **14px**: Buttons, inputs, controls
- **9999px (pill)**: Status chips, badges, tags

## Spacing Scale

Consistent spacing untuk rhythm dan hierarchy.

- **4px**: Micro spacing (icon-text gaps, tight elements)
- **8px**: Small spacing (card internal padding steps)
- **12px**: Medium spacing (section internal gaps)
- **16px**: Standard spacing (between cards, section padding horizontal)
- **20px**: Large spacing (card padding, comfortable breathing room)
- **24px**: Extra large (section padding top/bottom small)
- **28px+**: Major section separators

## Identity Motif

**Oversized Kitchen Icon Bleeding Off Corner**

Recurring visual gesture: Large (100-130px) kitchen-related icons (eco leaf, pot, utensil) positioned at top-right corner with low opacity (white10-white20), partially bleeding off the container edge.

**Purpose:** Creates unique visual signature tanpa mengganggu readability. Adds warmth dan recognizability tanpa perlu decorative elements tambahan.

**Implementation:**
```dart
Stack(
  children: [
    Positioned(
      right: -18,
      top: -18,
      child: Icon(Icons.eco_rounded, size: 130, color: Colors.white10),
    ),
    // Main content here
  ],
)
```

**Locations:**
- Hero band (leaf icon)
- Major feature sections
- Modals/sheets headers

## Component Patterns

### Status Badges
**Capsule shape dengan functional purpose**, bukan decorative.

- Real states: "Aman", "Perlu diolah", "Kedaluwarsa" (stock status)
- Thresholds: "Optimal", "Mendekati" (nutrition progress)
- Brand labels: "Cerdas", "Kemenkes" (feature highlights)

**Never:** Generic "AI Powered", decorative badges without meaning.

### Cards
**Varied layouts** reflecting content hierarchy, bukan copy-paste uniform.

- Horizontal: Stock items, meal history (image + content + action)
- Vertical: Stats, metrics (icon top, value, label)
- Mixed: Feature highlights (icon left, badge right)

**Border:** 1px solid `border` color
**Shadow:** Selective, only for elevated cards (blur 10, offset 3, alpha 0.03)

### Buttons
**Primary:** `primaryDark` background, white text, 14px radius, 52px min height
**Secondary:** White background, `primaryDark` text/border, same dimensions
**Text:** No background, `primary` text, minimal padding

**CTA specificity:** Never "Get Started", always contextual ("Masuk ke Akun", "Buat Resep dengan AI")

### Inputs
**14px radius**, clear focus states (2px `primary` border), comfortable padding (16px horizontal/vertical).

### Progress Indicators
**Linear:** 6-7px height, 9999px radius, untuk HPK tracking, nutrition progress
**Circular:** 12px stroke, 170px diameter, untuk dashboard summaries

## Layout Principles

### Hero Band Hierarchy
Gradien `primaryDeep` → `primary` memberikan **hierarchy level 1** yang mengangkat greeting above white cards. Documented inline di `home_page.dart:33`.

### Section Stacking
Alternating backgrounds untuk visual breaks: gradien hero → white card → white alert → mint tint banner → white section.

### Grid & Spacing
- Horizontal padding: 16px page level, 20px card level
- Vertical spacing: 16px between major blocks
- No rigid 12-column grid; content-driven column counts

## Context & Audience

**Target:** Ibu rumah tangga Indonesia dengan anak usia 0-24 bulan (1000 HPK critical period)

**Purpose:**
- Prevent stunting melalui proper nutrition tracking
- Reduce food waste dengan smart fridge management
- Provide AI-powered recipe suggestions berdasarkan available ingredients
- Track child growth sesuai WHO standards
- Integrate dengan Posyandu/Puskesmas ecosystem

**Voice & Tone:**
- Warm, supportive, educational
- "Bunda" as primary address (respectful, maternal)
- Avoid medical jargon, use accessible Indonesian
- Evidence-based (reference Kemenkes, WHO) tanpa being preachy

## Implementation Notes

### Color Tokens
All colors defined di `lib/core/theme/app_colors.dart`. Never hardcode hex values di widgets.

### Font Loading
Google Fonts loaded via `google_fonts` package. Preload both Playfair Display dan Plus Jakarta Sans di app initialization.

### Responsive Behavior
- Mobile-first design
- Tap targets minimum 44x44px
- Comfortable spacing for thumb navigation
- Forms dengan proper keyboard types dan actions

### Accessibility
- WCAG AA contrast compliance (4.5:1 normal, 3:1 large)
- Keyboard navigable (Tab, Enter, Escape)
- Clear focus indicators
- Meaningful icon labels

## References

- Antislop audit reports: `anti-slop/audit-001.md` sampai `audit-004.md`
- Home page Design Read inline: `lib/features/home/presentation/pages/home_page.dart:27-36`
- Color definitions: `lib/core/theme/app_colors.dart`
