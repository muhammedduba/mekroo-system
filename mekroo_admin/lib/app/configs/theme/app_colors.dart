import 'package:flutter/material.dart';

/// Every color of the original dashboard (`reference/web/app/globals.css` + inline colors of `page.tsx`).
///
/// One constant per distinct value, named by its role. A value used by several rules is declared
/// once and the other roles point to it. The comment names the CSS rule it comes from.
abstract class AppColors {
  // Base
  static const Color background = Color(0xFFF7F9FA); // body background
  static const Color text = Color(0xFF17332B); // body color
  static const Color white = Color(0xFFFFFFFF); // input / sidebar / header / panels background
  static const Color brand = Color(0xFF34A853); // outline-color, .nav-dot, .bar-fill end, page.tsx default route color
  static const Color focus = brand;
  static const Color paragraph = Color(0xFF84918B); // p color
  static const Color label = Color(0xFF687970); // label color
  static const Color transparent = Colors.transparent;

  // Fields
  static const Color fieldBorder = Color(0xFFE1E7E4); // input,select border
  static const Color fieldText = Color(0xFF213D33); // input,select color
  static const Color colorSwatchBorder = Color(0xFF777777); // Chrome ::-webkit-color-swatch border

  // Sidebar
  static const Color sidebarBorder = Color(0xFFE5EAE7); // .sidebar border-left, .route-list border-left
  static const Color brandCaption = Color(0xFF8D9993); // .brand b span color
  static const Color brandGradientStart = Color(0xFF7FD670); // .brand-icon background
  static const Color brandGradientEnd = Color(0xFF28B790); // .brand-icon background
  static const Color workspaceBorder = Color(0xFFE8EEEA); // .workspace border
  static const Color workspaceIconBackground = Color(0xFFEEF4F0); // .workspace-icon background
  static const Color workspaceIcon = Color(0xFF3C7558); // .workspace-icon color
  static const Color sidebarCaption = Color(0xFF99A39E); // .workspace small, .profile small color
  static const Color navLabel = Color(0xFFA0AAA4); // .nav-label color
  static const Color navItem = Color(0xFF738179); // nav button color
  static const Color navItemActiveBackground = Color(0xFFEAF6EE); // nav button.active background
  static const Color navItemActive = Color(0xFF258549); // nav button.active color
  static const Color sideTipGradientStart = Color(0xFFEFF8F2); // .side-tip background
  static const Color sideTipGradientEnd = Color(0xFFF6F9F5); // .side-tip background
  static const Color sideTipBorder = Color(0xFFE6EFE7); // .side-tip border
  static const Color sideTipIcon = Color(0xFF4D9A68); // .side-tip svg color
  static const Color sideTipLink = Color(0xFF31864B); // .side-tip a color
  static const Color avatarRing = Color(0xFFDCE6DF); // .avatar box-shadow
  static const Color avatarBackground = Color(0xFFE7F0E9); // .avatar background
  static const Color avatarText = Color(0xFF668475); // .avatar color

  // Header
  static const Color headerBorder = Color(0xFFE6EBE8); // header border-bottom
  static const Color breadcrumb = Color(0xFF9AA49F); // .breadcrumb color
  static const Color breadcrumbCurrent = Color(0xFF4C6459); // .breadcrumb b color
  static const Color saveState = Color(0xFF7D8D82); // .save-state color
  static const Color live = Color(0xFF39AA65); // .save-state i, .live-dot background
  static const Color unsaved = Color(0xFFD99936); // .save-state.unsaved i background
  static const Color eyebrow = Color(0xFF8C9D92); // .eyebrow color

  // Buttons
  static const Color buttonBorder = Color(0xFFDFE7E1); // .button border
  static const Color buttonHover = Color(0xFFF3F8F4); // .button:hover background
  static const Color buttonPrimary = Color(
    0xFF2E9D52,
  ); // .button.primary background & border, .read-status.active color
  static const Color buttonPrimaryShadow = Color(0x122E9D52); // .button.primary box-shadow
  static const Color buttonPrimaryHover = Color(0xFF278947); // .button.primary:hover background
  static const Color iconButton = Color(0xFF8F9C94); // .icon-button color
  static const Color danger = Color(0xFFC25555); // .danger:hover color

  // Banners
  static const Color sampleBackground = Color(0xFFF1F7F0); // .sample background
  static const Color sampleBorder = Color(0xFFE4ECDF); // .sample border
  static const Color sampleText = Color(0xFF7B8873); // .sample color
  static const Color sampleBadge = Color(0xFF557D4B); // .sample span color
  static const Color sampleBadgeBackground = Color(0xFFE4EEDF); // .sample span background
  static const Color errorBackground = Color(0xFFFFF0ED); // .error background
  static const Color errorBorder = Color(0xFFEDCFC8); // .error border
  static const Color errorText = Color(0xFFA34E40); // .error color

  // Stats
  static const Color statBorder = Color(0xFFE4EAE6); // .stats>div border
  static const Color statGreenBackground = Color(0xFFEDF7EF); // .green background
  static const Color statGreen = Color(0xFF35A259); // .green color
  static const Color statBlueBackground = Color(0xFFEDF6FB); // .blue background
  static const Color statBlue = Color(0xFF479DC4); // .blue color
  static const Color statPurpleBackground = Color(0xFFF3EFFA); // .purple background
  static const Color statPurple = Color(0xFF8B73C0); // .purple color
  static const Color statAmberBackground = Color(0xFFFCF6E9); // .amber background
  static const Color statAmber = Color(0xFFC49C47); // .amber color
  static const Color statLabel = Color(0xFF8E9992); // .stats small color
  static const Color statCaption = Color(0xFFA0AAA3); // .stats em, .map-bottom small color

  // Routes toolbar & list
  static const Color countChipBackground = Color(0xFFEAF0EC); // .city-select span background
  static const Color countChip = Color(0xFF85958A); // .city-select span color
  static const Color searchBorder = Color(0xFFE2E8E4); // .search border
  static const Color editorBorder = Color(0xFFE1E7E3); // .editor border
  static const Color listCount = Color(0xFF8DA094); // .list-heading span color
  static const Color routeCardSelectedBackground = Color(0xFFF1F8F2); // .route-card.selected background
  static const Color routeCardSelectedBorder = Color(0xFFB9DBC2); // .route-card.selected border-color
  static const Color routeCardMeta = Color(0xFF8F9F92); // .route-card small color
  static const Color routeCardMetaDot = Color(0xFFA5B1A8); // .route-card small i background
  static const Color statusDraft = Color(0xFFA09A7E); // .status color
  static const Color statusActive = Color(0xFF31964F); // .status.active color
  static const Color listFooter = Color(0xFFA0ADA3); // .list-footer color

  // Map
  static const Color mapAreaBackground = Color(0xFFEEF0EB); // .map-area background
  static const Color mapBackground = Color(0xFFE8EDE5); // .map background
  static const Color shadow13 = Color(0x22000000); // #0002: .pin, .toast, .modal box-shadow
  static const Color shadow7 = Color(0x11000000); // #0001: .pin span, .map-label, .map-tools, .map-note box-shadow
  static const Color shadow27 = Color(0x44000000); // #0004: .phone box-shadow
  static const Color pinLabel = Color(0xFF385441); // .pin span color
  static const Color mapLabelBorder = Color(0xFFE0E6E0); // .map-label border
  static const Color mapLabelMuted = Color(0xFFABB4AD); // .map-label>span color
  static const Color mapToolDivider = Color(0xFFEDF0EC); // .map-tools button border-bottom
  static const Color mapNoteBackground = Color(0xEDFFFEF9); // .map-note background
  static const Color attributionBackground = Color(0xBDFFFFFF); // .attribution background
  static const Color mapErrorBackground = Color(0xFFFFF3D9); // .map-error background
  static const Color mapBottomBorder = Color(0xFFE5EBE5); // .map-bottom border-top
  static const Color mapBottomMeta = Color(0xFF819088); // .map-bottom>div>span color

  // Details & points
  static const Color detailsBorder = Color(0xFFE4EAE5); // .details border, .point border
  static const Color pointsHeadingBorder = Color(0xFFE7ECE7); // .points-heading border-top
  static const Color pointsCount = Color(0xFF9AABA0); // .points-heading span color
  static const Color pointIndexBorder = Color(0xFFD9E8DD); // .point-index border
  static const Color pointRole = Color(0xFF9BA79E); // .point-meta span color
  static const Color pointArrow = Color(0xFF84998A); // .point-meta button color
  static const Color pointDetails = Color(0xFF9BA99F); // .point details color
  static const Color estimateNote = Color(0xFF9BAC9F); // .estimate-note color
  static const Color empty = Color(0xFF97A69C); // .empty color

  // Route summary
  static const Color summaryLabel = Color(0xFF94A398); // .route-summary>span color
  static const Color summaryValue = Color(0xFF2E4B38); // .route-summary b color
  static const Color readStatus = Color(0xFF9B9477); // .read-status color
  static const Color readStatusBackground = Color(0xFFF5F3EA); // .read-status background
  static const Color readStatusActiveBackground = Color(0xFFEAF5EC); // .read-status.active background
  static const Color readStatusActive = buttonPrimary;
  static const Color readPointConnector = Color(0xFFC8DACD); // .read-point:after border-right
  static const Color readPointRole = Color(0xFF97A79C); // .read-point small color
  static const Color editIndicator = Color(0xFF91A095); // .edit-indicator color

  // Panels & tables
  static const Color panelBorder = Color(0xFFE0E8E2); // .panel border
  static const Color tableHeader = Color(0xFF98A49B); // th color
  static const Color tableHeaderBorder = Color(0xFFE6ECE7); // th border-bottom
  static const Color tableRowBorder = Color(0xFFEDF1ED); // td border-bottom
  static const Color infoBoxBackground = Color(0xFFF3F8F2); // .info-box background
  static const Color footer = Color(0xFFA7B0AA); // footer color

  // Charts
  static const Color chartBorder = Color(0xFFE1E8E3); // .chart-panel border
  static const Color chartIcon = Color(0xFF91A499); // .chart-heading>svg color
  static const Color barTrack = Color(0xFFF2F6F3); // .bar-track background
  static const Color barGradientStart = Color(0xFF79C78D); // .bar-fill background
  static const Color barGradientEnd = brand;
  static const Color chartCaption = Color(0xFF96A49A); // .chart-caption color
  static const Color chartDivider = Color(0xFFEDF1EE); // .chart-caption border-top, .overview-metric border-bottom
  static const Color donutLabel = Color(0xFF8A9A8E); // .donut span color
  static const Color donutTrack = Color(0xFFE7EDE9); // page.tsx donut conic-gradient & legend
  static const Color durationCode = Color(0xFF99A69D); // .duration-chart small color
  static const Color overviewLabel = Color(0xFF819388); // .overview-metric color
  static const Color overviewValue = Color(0xFF264E37); // .overview-metric strong color
  static const Color overviewUnit = Color(0xFF98A69C); // .overview-metric small color
  static const Color dashboardNote = Color(0xFF92A096); // .dashboard-note color

  // Overlay, modal & toast
  static const Color overlayScrim = Color(0x8815291F); // .overlay background
  static const Color toastBackground = Color(0xFF1C4A32); // .toast background

  // Phone preview
  static const Color phoneFrame = Color(0xFF20352B); // .phone border
  static const Color previewRole = Color(0xFFA2AFA5); // .preview-point small color
  static const Color previewNote = Color(0xFF9AAA9E); // .phone-sheet>small color

  // Demo data
  static const Color demoRouteBlue = Color(0xFF32ADE6); // page.tsx demo route A/6 color
}
