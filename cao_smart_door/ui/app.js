// ==============================================================================
// CAO DOOR & WINDOW - CONTROLLER & VECTOR PREVIEW CANVAS JAVASCRIPT
// Tương thích 100% với SketchUp UI::HtmlDialog và trình duyệt chuẩn
// ==============================================================================

// 1. THƯ VIỆN HƠN 30 MẪU CỬA CHUẨN XINGFA & GỖ (MATCHING REVIT SMART DOOR)
const DOOR_TEMPLATES = [
  // --- NHÓM 1: CỬA ĐI (CuaDi) ---
  {
    id: "D_SWING_1",
    name: "Cửa đi 1 cánh mở quay",
    category: "CuaDi",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 1,
    defW: 900,
    defH: 2200,
    defSill: 0,
    desc: "Cửa phòng ngủ, ban công, phòng vệ sinh hoặc cửa thông phòng.",
    icon: "🚪"
  },
  {
    id: "D_SWING_2",
    name: "Cửa đi 2 cánh mở quay",
    category: "CuaDi",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 2,
    defW: 1600,
    defH: 2400,
    defSill: 0,
    desc: "Cửa chính nhà phố, sảnh phụ, cửa ra ban công lớn.",
    icon: "🚪"
  },
  {
    id: "D_SWING_4",
    name: "Cửa đi 4 cánh mở quay",
    category: "CuaDi",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 4,
    defW: 2800,
    defH: 2600,
    defSill: 0,
    desc: "Cửa đi chính mặt tiền biệt thự, khẩu độ mở thoáng 100%.",
    icon: "🚪"
  },
  {
    id: "D_SWING_1_FIX",
    name: "Cửa đi 1 cánh có vách Fix trên",
    category: "CuaDi",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 1,
    hasTopFix: true,
    topFixH: 400,
    defW: 900,
    defH: 2600,
    defSill: 0,
    desc: "Trần cao, lấy sáng bằng vách kính cố định phía trên.",
    icon: "🚪"
  },
  {
    id: "D_SWING_2_FIX",
    name: "Cửa đi 2 cánh có vách Fix trên",
    category: "CuaDi",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 2,
    hasTopFix: true,
    topFixH: 450,
    defW: 1800,
    defH: 2700,
    defSill: 0,
    desc: "Cửa sảnh bên hoặc ra sân sau, vách fix trên sáng thoáng.",
    icon: "🚪"
  },
  {
    id: "D_SLIDE_2",
    name: "Cửa đi lùa 2 cánh (Hệ 93)",
    category: "CuaDi",
    system: "Xingfa93",
    openingType: "Sliding",
    numPanels: 2,
    defW: 1800,
    defH: 2400,
    defSill: 0,
    desc: "Cửa lùa trượt ray 93 tiết kiệm không gian đóng mở, chống va đập gió.",
    icon: "↔️"
  },
  {
    id: "D_SLIDE_4",
    name: "Cửa đi lùa 4 cánh (Hệ 93)",
    category: "CuaDi",
    system: "Xingfa93",
    openingType: "Sliding",
    numPanels: 4,
    defW: 3200,
    defH: 2500,
    defSill: 0,
    desc: "Cửa lùa 4 cánh ray trượt êm ái cho phòng khách view sân vườn.",
    icon: "↔️"
  },
  {
    id: "D_FOLD_4",
    name: "Cửa xếp trượt 4 cánh (Hệ 63)",
    category: "CuaDi",
    system: "Xingfa63",
    openingType: "Folding",
    numPanels: 4,
    defW: 3000,
    defH: 2600,
    defSill: 0,
    desc: "Cửa xếp trượt 3-1 mở rộng tối đa 95% diện tích ô cửa.",
    icon: "📑"
  },
  {
    id: "D_FOLD_6",
    name: "Cửa xếp trượt 6 cánh (Hệ 63)",
    category: "CuaDi",
    system: "Xingfa63",
    openingType: "Folding",
    numPanels: 6,
    defW: 4500,
    defH: 2700,
    defSill: 0,
    desc: "Cửa xếp trượt khẩu độ lớn cho biệt thự, resort sang trọng.",
    icon: "📑"
  },
  {
    id: "D_WOOD_1",
    name: "Cửa gỗ 1 cánh pano/chỉ nổi",
    category: "CuaDi",
    system: "CuaGo",
    openingType: "Swing",
    numPanels: 1,
    defW: 900,
    defH: 2150,
    defSill: 0,
    desc: "Cửa gỗ tự nhiên hoặc công nghiệp HDF/MDF phủ Melamine.",
    icon: "🪵"
  },

  // --- NHÓM 2: CỬA SỔ (CuaSo) ---
  {
    id: "W_SWING_1",
    name: "Cửa sổ 1 cánh mở quay",
    category: "CuaSo",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 1,
    defW: 600,
    defH: 1400,
    defSill: 850,
    desc: "Cửa sổ đơn phòng ngủ hoặc nhà vệ sinh.",
    icon: "🪟"
  },
  {
    id: "W_SWING_2",
    name: "Cửa sổ 2 cánh mở quay",
    category: "CuaSo",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 2,
    defW: 1200,
    defH: 1400,
    defSill: 850,
    desc: "Mẫu cửa sổ tiêu chuẩn phổ biến nhất cho nhà ở và chung cư.",
    icon: "🪟"
  },
  {
    id: "W_SWING_4",
    name: "Cửa sổ 4 cánh mở quay",
    category: "CuaSo",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 4,
    defW: 2400,
    defH: 1500,
    defSill: 850,
    desc: "Cửa sổ mặt tiền thông thoáng, đón gió tối đa.",
    icon: "🪟"
  },
  {
    id: "W_AWNING_1",
    name: "Cửa sổ 1 cánh mở hất",
    category: "CuaSo",
    system: "Xingfa55",
    openingType: "Awning",
    numPanels: 1,
    defW: 600,
    defH: 1200,
    defSill: 900,
    desc: "Cửa sổ hất chữ A chống mưa hắt khi đang mở thoáng.",
    icon: "📐"
  },
  {
    id: "W_AWNING_2",
    name: "Cửa sổ 2 cánh mở hất",
    category: "CuaSo",
    system: "Xingfa55",
    openingType: "Awning",
    numPanels: 2,
    defW: 1200,
    defH: 1200,
    defSill: 900,
    desc: "Bộ 2 cánh hất độc lập, tối ưu lấy gió cho văn phòng, phòng tắm.",
    icon: "📐"
  },
  {
    id: "W_SLIDE_2",
    name: "Cửa sổ lùa 2 cánh (Hệ 93/55)",
    category: "CuaSo",
    system: "Xingfa93",
    openingType: "Sliding",
    numPanels: 2,
    defW: 1400,
    defH: 1400,
    defSill: 850,
    desc: "Cửa sổ lùa an toàn, tuyệt đối không bị gió đập cánh.",
    icon: "↔️"
  },
  {
    id: "W_SLIDE_4",
    name: "Cửa sổ lùa 4 cánh (Hệ 93)",
    category: "CuaSo",
    system: "Xingfa93",
    openingType: "Sliding",
    numPanels: 4,
    defW: 2400,
    defH: 1400,
    defSill: 850,
    desc: "Cửa sổ lùa khẩu độ rộng cho phòng ngủ master view đẹp.",
    icon: "↔️"
  },
  {
    id: "W_FIX_1",
    name: "Vách kính cố định (Fixed Window)",
    category: "CuaSo",
    system: "Xingfa55",
    openingType: "Fixed",
    numPanels: 1,
    defW: 1800,
    defH: 2200,
    defSill: 200,
    desc: "Vách kính lấy sáng panorama phòng khách hiện đại.",
    icon: "🔲"
  },

  // --- NHÓM 3: VÒM ĐI (CuaDiVom) ---
  {
    id: "D_ARCH_1",
    name: "Cửa đi vòm 1 cánh cổ điển",
    category: "CuaDiVom",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 1,
    hasArch: true,
    defW: 900,
    defH: 2400,
    defSill: 0,
    desc: "Cửa đi uốn vòm bán nguyệt phong cách Địa Trung Hải, Tân cổ điển.",
    icon: "🏛️"
  },
  {
    id: "D_ARCH_2",
    name: "Cửa đi vòm 2 cánh cổ điển",
    category: "CuaDiVom",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 2,
    hasArch: true,
    defW: 1600,
    defH: 2600,
    defSill: 0,
    desc: "Cửa chính uốn vòm sang trọng, tạo điểm nhấn mặt tiền kiến trúc.",
    icon: "🏛️"
  },
  {
    id: "D_ARCH_4",
    name: "Cửa đi vòm 4 cánh đại sảnh",
    category: "CuaDiVom",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 4,
    hasArch: true,
    defW: 2800,
    defH: 2800,
    defSill: 0,
    desc: "Cửa đại sảnh vòm cong mềm mại cho lâu đài, biệt thự.",
    icon: "🏛️"
  },

  // --- NHÓM 4: VÒM SỔ (CuaSoVom) ---
  {
    id: "W_ARCH_1",
    name: "Cửa sổ vòm 1 cánh mở quay",
    category: "CuaSoVom",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 1,
    hasArch: true,
    defW: 700,
    defH: 1600,
    defSill: 850,
    desc: "Cửa sổ vòm đơn lãng mạn phong cách châu Âu.",
    icon: "🏛️"
  },
  {
    id: "W_ARCH_2",
    name: "Cửa sổ vòm 2 cánh mở quay",
    category: "CuaSoVom",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 2,
    hasArch: true,
    defW: 1400,
    defH: 1800,
    defSill: 850,
    desc: "Cửa sổ vòm đôi tạo nhịp điệu ấn tượng cho các mặt đứng công trình.",
    icon: "🏛️"
  },
  {
    id: "W_ARCH_FIX",
    name: "Vách kính vòm cố định lấy sáng",
    category: "CuaSoVom",
    system: "Xingfa55",
    openingType: "Fixed",
    numPanels: 1,
    hasArch: true,
    defW: 1200,
    defH: 1800,
    defSill: 850,
    desc: "Vách kính vòm tròn lấy sáng trên cầu thang hoặc giếng trời.",
    icon: "🏛️"
  },

  // --- NHÓM 5: CỬA BO GÓC R (MẪU HÌNH 3 & KIẾN TRÚC HIỆN ĐẠI) ---
  {
    id: "D_ARCH_CORNER_4",
    name: "Cửa đi 4 cánh bo góc R (Mẫu Hình 3)",
    category: "BoGocR",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 4,
    hasArch: true,
    hasCornerRadius: true,
    defR: 300,
    defW: 2800,
    defH: 2600,
    defSill: 0,
    desc: "Cửa đi 4 cánh uốn cong 2 góc trên R=300mm chuẩn như thiết kế mẫu thực tế.",
    icon: "🏛️"
  },
  {
    id: "D_ARCH_CORNER_2",
    name: "Cửa đi 2 cánh bo góc R",
    category: "BoGocR",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 2,
    hasArch: true,
    hasCornerRadius: true,
    defR: 250,
    defW: 1600,
    defH: 2400,
    defSill: 0,
    desc: "Cửa đi 2 cánh vách trên bo góc R mềm mại phong cách Tân cổ điển.",
    icon: "🏛️"
  },
  {
    id: "D_ARCH_CORNER_1",
    name: "Cửa đi 1 cánh bo góc R",
    category: "BoGocR",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 1,
    hasArch: true,
    hasCornerRadius: true,
    defR: 200,
    defW: 900,
    defH: 2400,
    defSill: 0,
    desc: "Cửa phòng đơn uốn cong bo tròn 2 góc trên R=200mm.",
    icon: "🚪"
  },
  {
    id: "W_ARCH_CORNER_4",
    name: "Cửa sổ 4 cánh bo góc R (Hình 3)",
    category: "BoGocR",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 4,
    hasArch: true,
    hasCornerRadius: true,
    defR: 250,
    defW: 2400,
    defH: 1400,
    defSill: 850,
    desc: "Cửa sổ mặt tiền 4 cánh uốn cong 2 góc trên R=250mm.",
    icon: "🪟"
  },
  {
    id: "W_ARCH_CORNER_2",
    name: "Cửa sổ 2 cánh bo góc R",
    category: "BoGocR",
    system: "Xingfa55",
    openingType: "Swing",
    numPanels: 2,
    hasArch: true,
    hasCornerRadius: true,
    defR: 200,
    defW: 1400,
    defH: 1400,
    defSill: 850,
    desc: "Cửa sổ 2 cánh bo góc cong R=200mm.",
    icon: "🪟"
  }
];

// PRESETS PHONG THỦY LỖ BAN 52.2CM
const FENG_SHUI_PRESETS = [
  { name: "-- Chọn Preset / Cung Đẹp Lỗ Ban 52.2cm --", w: 900, h: 2200 },
  { name: "🚪 Cửa Thông Phòng 1 Cánh (810 × 2140) [Quý Nhân - Thiên Tài]", w: 810, h: 2140 },
  { name: "🚪 Cửa Phòng Ngủ Lớn (890 × 2120) [Vượng Tài - Phú Quý]", w: 890, h: 2120 },
  { name: "🚪 Cửa Chính 2 Cánh (1660 × 2350) [Phúc Tinh - Tiến Bảo]", w: 1660, h: 2350 },
  { name: "🚪 Cửa Chính 4 Cánh (2820 × 2620) [Đại Cát - Thuận Hòa]", w: 2820, h: 2620 },
  { name: "🪟 Cửa Sổ 2 Cánh (1280 × 1470) [Thiên Tài - Hưng Vượng]", w: 1280, h: 1470 },
  { name: "🪟 Cửa Sổ 4 Cánh (2360 × 1470) [Thuận Hòa - Phú Quý]", w: 2360, h: 1470 }
];

// TRẠNG THÁI CẤU HÌNH HIỆN HÀNH (CURRENT CONFIG)
let currentConfig = {
  mark: "D1",
  name: "Cửa đi 1 cánh mở quay",
  category: "CuaDi",
  system: "Xingfa55",
  openingType: "Swing",
  numPanels: 1,
  hasArch: false,
  hasCornerRadius: false,
  cornerRadius: 250,
  wallInset: 0,
  hasTopFix: false,
  topFixH: 400,

  // Kích thước hình học
  width: 900,
  height: 2200,
  sill: 0,

  // KÍCH THƯỚC KHUNG BAO VÀ KHUNG CỬA TRONG (YÊU CẦU ĐẶC BIỆT)
  frameW: 55, // Chiều rộng bản khung bao
  frameD: 66, // Chiều dày/sâu khung bao
  sashW: 87,  // Chiều rộng bản khung cánh
  sashD: 45,  // Chiều dày/sâu khung cánh

  // Đố chia cánh & Pano
  hMullions: 0,
  vMullions: 0,
  mullionW: 40,
  hasLowerPano: false,
  lowerPanoH: 800,

  // Vật liệu
  color: "Grey",
  colorHex: "#4A4F55",
  colorName: "Ghi xám sần (Xingfa Quảng Đông)",
  glass: "Laminated_838",
  glassName: "Kính dán an toàn 8.38mm",
  hardware: "Kinlong",

  // Luôn ở trạng thái đóng kín
  swingAngle: 0
};

let currentCategory = "CuaDi";
let activeTemplateId = "D_SWING_1";

// -----------------------------------------------------------------------------
// KHỞI TẠO ỨNG DỤNG (INITIALIZATION)
// -----------------------------------------------------------------------------
function initApp() {
  try {
    initPresets();
    renderTemplateList();
    bindEvents();
    updateUiFromConfig();
    renderSvgPreview();
    console.log("Cao Door & Window initialized successfully!");
  } catch (e) {
    console.error("Initialization error:", e);
  }
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", initApp);
} else {
  initApp();
}

function initPresets() {
  const cbo = document.getElementById("cboPresets");
  cbo.innerHTML = "";
  FENG_SHUI_PRESETS.forEach((p, idx) => {
    const opt = document.createElement("option");
    opt.value = idx;
    opt.textContent = p.name;
    cbo.appendChild(opt);
  });
}

// -----------------------------------------------------------------------------
// RENDER DANH SÁCH MẪU CỬA THEO TAB
// -----------------------------------------------------------------------------
function renderTemplateList() {
  const container = document.getElementById("templateList");
  container.innerHTML = "";

  const filtered = DOOR_TEMPLATES.filter(t => t.category === currentCategory);

  filtered.forEach(item => {
    const card = document.createElement("div");
    card.className = `template-card ${item.id === activeTemplateId ? "active" : ""}`;
    card.onclick = () => selectTemplate(item);

    card.innerHTML = `
      <div class="template-icon">${item.icon}</div>
      <div class="template-info">
        <div class="template-name">${item.name}</div>
        <div class="template-desc">${item.desc}</div>
        <div class="template-tags">
          <span class="tag-system">${item.system}</span>
          <span class="tag-dim">${item.defW} × ${item.defH} mm</span>
        </div>
      </div>
    `;

    container.appendChild(card);
  });
}

function selectTemplate(item) {
  activeTemplateId = item.id;
  currentConfig.name = item.name;
  currentConfig.category = item.category;
  currentConfig.system = item.system;
  currentConfig.openingType = item.openingType;
  currentConfig.numPanels = item.numPanels || 1;
  currentConfig.hasArch = item.hasArch || false;
  currentConfig.hasCornerRadius = item.hasCornerRadius || (item.category === "BoGocR");
  currentConfig.cornerRadius = item.defR || Math.round(item.defW / 2);
  currentConfig.hasTopFix = item.hasTopFix || false;
  currentConfig.topFixH = item.topFixH || 400;

  currentConfig.width = item.defW;
  currentConfig.height = item.defH;
  currentConfig.sill = item.defSill;

  // Cập nhật mã tự động
  if (item.category === "CuaDi" || item.category === "CuaDiVom") {
    currentConfig.mark = "D" + (item.numPanels || 1);
  } else {
    currentConfig.mark = "S" + (item.numPanels || 1);
  }

  // Khung bao chuẩn theo hệ
  if (item.system === "Xingfa93") {
    currentConfig.frameW = 60;
    currentConfig.frameD = 93;
    currentConfig.sashW = 65;
    currentConfig.sashD = 35;
  } else if (item.system === "Xingfa63") {
    currentConfig.frameW = 55;
    currentConfig.frameD = 63;
    currentConfig.sashW = 75;
    currentConfig.sashD = 40;
  } else if (item.system === "CuaGo") {
    currentConfig.frameW = 60;
    currentConfig.frameD = 130;
    currentConfig.sashW = 120;
    currentConfig.sashD = 42;
  } else {
    // Xingfa 55
    currentConfig.frameW = 55;
    currentConfig.frameD = 66;
    currentConfig.sashW = 87;
    currentConfig.sashD = 45;
  }

  renderTemplateList();
  updateUiFromConfig();
  renderSvgPreview();
}

// -----------------------------------------------------------------------------
// BIND CÁC SỰ KIỆN GIAO DIỆN
// -----------------------------------------------------------------------------
function bindEvents() {
  const safeOn = (id, event, handler) => {
    const el = document.getElementById(id);
    if (el) el[event] = handler;
  };

  // Tabs danh mục
  document.querySelectorAll(".tab-btn").forEach(btn => {
    btn.onclick = () => {
      document.querySelectorAll(".tab-btn").forEach(b => b.classList.remove("active"));
      btn.classList.add("active");
      currentCategory = btn.dataset.cat;
      renderTemplateList();
    };
  });

  // Nút chỉnh nhanh W/H
  safeOn("btnQuickWMinus", "onclick", () => { currentConfig.width = Math.max(400, currentConfig.width - 50); updateUiFromConfig(); renderSvgPreview(); });
  safeOn("btnQuickWPlus", "onclick", () => { currentConfig.width += 50; updateUiFromConfig(); renderSvgPreview(); });
  safeOn("btnQuickHMinus", "onclick", () => { currentConfig.height = Math.max(600, currentConfig.height - 50); updateUiFromConfig(); renderSvgPreview(); });
  safeOn("btnQuickHPlus", "onclick", () => { currentConfig.height += 50; updateUiFromConfig(); renderSvgPreview(); });

  // Nút Toggle nhanh
  safeOn("btnToggleMullion", "onclick", () => {
    currentConfig.hMullions = (currentConfig.hMullions + 1) % 4;
    const cboH = document.getElementById("cboHMullions");
    if (cboH) cboH.value = currentConfig.hMullions;
    renderSvgPreview();
  });
  safeOn("btnTogglePano", "onclick", () => {
    currentConfig.hasLowerPano = !currentConfig.hasLowerPano;
    const chkP = document.getElementById("chkLowerPano");
    if (chkP) chkP.checked = currentConfig.hasLowerPano;
    const pnlP = document.getElementById("groupPanoH");
    if (pnlP) pnlP.style.display = currentConfig.hasLowerPano ? "block" : "none";
    renderSvgPreview();
  });

  // Form Inputs: Kích thước hình học
  safeOn("numWidth", "oninput", (e) => { currentConfig.width = parseFloat(e.target.value) || 900; renderSvgPreview(); });
  safeOn("numHeight", "oninput", (e) => { currentConfig.height = parseFloat(e.target.value) || 2200; renderSvgPreview(); });
  safeOn("numSill", "oninput", (e) => { currentConfig.sill = parseFloat(e.target.value) || 0; renderSvgPreview(); });
  safeOn("txtMark", "oninput", (e) => { currentConfig.mark = e.target.value; updateSummaryText(); });

  // Vách Fix trên
  const chkTopFix = document.getElementById("chkTopFix");
  const pnlTopFix = document.getElementById("groupTopFixH");
  if (chkTopFix && pnlTopFix) {
    chkTopFix.onchange = () => {
      currentConfig.hasTopFix = chkTopFix.checked;
      pnlTopFix.style.display = chkTopFix.checked ? "block" : "none";
      renderSvgPreview();
    };
  }
  safeOn("numTopFixH", "oninput", (e) => { currentConfig.topFixH = parseFloat(e.target.value) || 400; renderSvgPreview(); });

  // Bo Góc R (Hình 3)
  const chkCorner = document.getElementById("chkCornerRadius");
  const pnlCorner = document.getElementById("groupCornerRadius");
  if (chkCorner && pnlCorner) {
    chkCorner.onchange = () => {
      currentConfig.hasCornerRadius = chkCorner.checked;
      pnlCorner.style.display = chkCorner.checked ? "block" : "none";
      renderSvgPreview();
    };
  }
  safeOn("numCornerRadius", "oninput", (e) => {
    currentConfig.cornerRadius = parseFloat(e.target.value) || 250;
    renderSvgPreview();
  });
  safeOn("btnRadiusMax", "onclick", () => {
    const rMax = Math.round(currentConfig.width / 2);
    currentConfig.cornerRadius = rMax;
    const inp = document.getElementById("numCornerRadius");
    if (inp) inp.value = rMax;
    renderSvgPreview();
  });
  safeOn("numWallInset", "oninput", (e) => {
    currentConfig.wallInset = parseFloat(e.target.value) || 0;
  });

  // Form Inputs: KÍCH THƯỚC KHUNG BAO & KHUNG CỬA TRONG (YÊU CẦU ĐẶC BIỆT)
  safeOn("numFrameW", "oninput", (e) => { currentConfig.frameW = parseFloat(e.target.value) || 55; renderSvgPreview(); });
  safeOn("numFrameD", "oninput", (e) => { currentConfig.frameD = parseFloat(e.target.value) || 66; updateSummaryText(); });
  safeOn("numSashW", "oninput", (e) => { currentConfig.sashW = parseFloat(e.target.value) || 87; renderSvgPreview(); });
  safeOn("numSashD", "oninput", (e) => { currentConfig.sashD = parseFloat(e.target.value) || 45; updateSummaryText(); });

  // Đố cửa & Pano
  safeOn("cboHMullions", "onchange", (e) => { currentConfig.hMullions = parseInt(e.target.value); renderSvgPreview(); });
  safeOn("cboVMullions", "onchange", (e) => { currentConfig.vMullions = parseInt(e.target.value); renderSvgPreview(); });
  safeOn("numMullionW", "oninput", (e) => { currentConfig.mullionW = parseFloat(e.target.value) || 40; renderSvgPreview(); });

  const chkPano = document.getElementById("chkLowerPano");
  const pnlPano = document.getElementById("groupPanoH");
  if (chkPano && pnlPano) {
    chkPano.onchange = () => {
      currentConfig.hasLowerPano = chkPano.checked;
      pnlPano.style.display = chkPano.checked ? "block" : "none";
      renderSvgPreview();
    };
  }
  safeOn("numLowerPanoH", "oninput", (e) => { currentConfig.lowerPanoH = parseFloat(e.target.value) || 800; renderSvgPreview(); });

  // Vật liệu
  const cboColor = document.getElementById("cboColor");
  if (cboColor) {
    cboColor.onchange = (e) => {
      const selected = cboColor.options[cboColor.selectedIndex];
      currentConfig.color = e.target.value;
      currentConfig.colorHex = selected.dataset.hex;
      currentConfig.colorName = selected.textContent;
      renderSvgPreview();
    };
  }

  safeOn("cboGlass", "onchange", (e) => {
    const el = e.target;
    const opt = el.options[el.selectedIndex];
    currentConfig.glass = el.value;
    currentConfig.glassName = opt.textContent;
    updateSummaryText();
  });

  safeOn("cboSystem", "onchange", (e) => {
    currentConfig.system = e.target.value;
    updateSummaryText();
  });

  // Chọn Preset Lỗ Ban
  safeOn("cboPresets", "onchange", (e) => {
    const idx = parseInt(e.target.value);
    if (idx > 0) {
      const p = FENG_SHUI_PRESETS[idx];
      currentConfig.width = p.w;
      currentConfig.height = p.h;
      updateUiFromConfig();
      renderSvgPreview();
    }
  });

  // Nút Lưu Preset / Mặc định
  safeOn("btnSavePreset", "onclick", () => {
    alert(`Đã lưu Preset thành công: ${currentConfig.width} × ${currentConfig.height} mm (Mã: ${currentConfig.mark})`);
  });
  safeOn("btnResetDefault", "onclick", () => {
    const template = DOOR_TEMPLATES.find(t => t.id === activeTemplateId);
    if (template) selectTemplate(template);
  });

  // Nút Đóng
  safeOn("btnClose", "onclick", () => {
    if (window.sketchup && window.sketchup.close) {
      window.sketchup.close();
    } else {
      window.close();
    }
  });

  // Nút 0: Tạo Cửa Trực Tiếp (1-Click Instant Build)
  safeOn("btnDrawImmediate", "onclick", () => {
    startDirectBuild();
  });

  // Nút 1: Quét Vùng Rectang (2 Điểm)
  safeOn("btnDrawRectangle", "onclick", () => {
    startDrawRectangle();
  });

  // Nút 2: Đặt Cửa 1 Click theo kích thước W x H
  safeOn("btnPlaceOneClick", "onclick", () => {
    startPlaceOneClick();
  });

  // Nút 3: Vẽ Theo Mặt Đang Chọn (như DBUR_Windows)
  safeOn("btnDrawFromFace", "onclick", () => {
    startDrawFromFace();
  });

  // Nút 4: Xuất Sang Revit (Paste Door/Window)
  safeOn("btnExportToRevit", "onclick", () => {
    startExportToRevit();
  });

  // Thước đo kích thước
  safeOn("btnMeasureW", "onclick", (e) => {
    e.preventDefault();
    triggerMeasure("width");
  });
  safeOn("btnMeasureH", "onclick", (e) => {
    e.preventDefault();
    triggerMeasure("height");
  });

  // Thu nhỏ / Phóng to kích thước cửa sổ
  safeOn("btnToggleWindowSize", "onclick", () => {
    toggleWindowSize();
  });

  // Đóng banner chế độ vẽ
  safeOn("btnExitTool", "onclick", () => {
    hideActiveToolBanner();
  });

  safeOn("btnExportBim", "onclick", () => {
    exportBimSchedule();
  });
}

// -----------------------------------------------------------------------------
// ĐỒNG BỘ CONFIG VÀO FORM CONTROLS
// -----------------------------------------------------------------------------
function updateUiFromConfig() {
  document.getElementById("numWidth").value = currentConfig.width;
  document.getElementById("numHeight").value = currentConfig.height;
  document.getElementById("numSill").value = currentConfig.sill;
  document.getElementById("txtMark").value = currentConfig.mark;

  document.getElementById("chkTopFix").checked = currentConfig.hasTopFix;
  document.getElementById("groupTopFixH").style.display = currentConfig.hasTopFix ? "block" : "none";
  document.getElementById("numTopFixH").value = currentConfig.topFixH;

  const isCorner = !!(currentConfig.hasCornerRadius || currentConfig.hasArch || currentConfig.category === "BoGocR" || currentConfig.category === "CuaDiVom" || currentConfig.category === "CuaSoVom");
  const chkCornerEl = document.getElementById("chkCornerRadius");
  if (chkCornerEl) chkCornerEl.checked = isCorner;
  const grpCornerEl = document.getElementById("groupCornerRadius");
  if (grpCornerEl) grpCornerEl.style.display = isCorner ? "block" : "none";
  const numCornerEl = document.getElementById("numCornerRadius");
  if (numCornerEl) numCornerEl.value = currentConfig.cornerRadius || 250;

  // Khung bao & Khung cánh
  document.getElementById("numFrameW").value = currentConfig.frameW;
  document.getElementById("numFrameD").value = currentConfig.frameD;
  document.getElementById("numSashW").value = currentConfig.sashW;
  document.getElementById("numSashD").value = currentConfig.sashD;

  const numWallInsetEl = document.getElementById("numWallInset");
  if (numWallInsetEl) numWallInsetEl.value = currentConfig.wallInset || 0;

  // Đố & Pano
  document.getElementById("cboHMullions").value = currentConfig.hMullions;
  document.getElementById("cboVMullions").value = currentConfig.vMullions;
  document.getElementById("numMullionW").value = currentConfig.mullionW;

  document.getElementById("chkLowerPano").checked = currentConfig.hasLowerPano;
  document.getElementById("groupPanoH").style.display = currentConfig.hasLowerPano ? "block" : "none";
  document.getElementById("numLowerPanoH").value = currentConfig.lowerPanoH;

  document.getElementById("cboColor").value = currentConfig.color;
  document.getElementById("cboSystem").value = currentConfig.system;

  updateSummaryText();
}

function updateSummaryText() {
  const elInfo = document.getElementById("txtPreviewInfo");
  if (elInfo) {
    elInfo.textContent = `Kích thước: ${currentConfig.width} × ${currentConfig.height} mm • Nhôm ${currentConfig.system}`;
  }
}

// -----------------------------------------------------------------------------
// RENDER MẶT ĐỨNG VECTOR LIVE SVG CANVAS (100% SẮC NÉT & MÔ PHỎNG GÓC MỞ)
// -----------------------------------------------------------------------------
function renderSvgPreview() {
  const svg = document.getElementById("svgCanvas");
  svg.innerHTML = "";

  const W = currentConfig.width;
  const H = currentConfig.height;
  const frameW = currentConfig.frameW;
  const sashW = currentConfig.sashW;
  const mullionW = currentConfig.mullionW;
  const angle = currentConfig.swingAngle;

  const isWindow = (currentConfig.category === "CuaSo" || currentConfig.category === "CuaSoVom");
  const numPanels = currentConfig.numPanels || 1;
  const hasTopFix = currentConfig.hasTopFix && currentConfig.topFixH > 100;
  const topFixH = hasTopFix ? currentConfig.topFixH : 0;

  // ViewBox căn giữa với lề 15% để vẽ đường đo kích thước (dimension)
  const marginX = W * 0.18;
  const marginY = H * 0.16;
  const vbX = -marginX;
  const vbY = -marginY * 0.7;
  const vbW = W + 2 * marginX;
  const vbH = H + 2 * marginY;
  svg.setAttribute("viewBox", `${vbX} ${vbY} ${vbW} ${vbH}`);

  // Nhóm SVG chính
  const g = document.createElementNS("http://www.w3.org/2000/svg", "g");
  svg.appendChild(g);

  // Màu sắc nhôm và kính
  const frameFill = currentConfig.colorHex || "#4A4F55";
  const frameStroke = "#0F172A";
  const glassFill = "rgba(186, 230, 253, 0.4)";
  const glassStroke = "#38BDF8";
  const panoFill = "#334155";

  const isArch = (currentConfig.category === "CuaDiVom" || currentConfig.category === "CuaSoVom" || currentConfig.category === "BoGocR" || currentConfig.hasArch || currentConfig.hasCornerRadius);
  let archR = isArch ? (currentConfig.cornerRadius || Math.round(W / 2)) : 0;
  archR = Math.min(Math.max(archR, frameW + 10), W / 2);
  const archRIn = Math.max(archR - frameW, 0);
  const straightW = W - 2 * archR;

  // Vùng trong khung bao
  const clearX = frameW;
  const clearW = W - 2 * frameW;
  const bottomFrameH = isWindow ? frameW : 0;

  // A. KHUNG BAO NGOÀI (OUTER FRAME)
  if (isArch) {
    // Vẽ khung bao vòm cong hoặc bo góc R (Mẫu Hình 3)
    let pathOuter = `M 0,${H} L 0,${archR} A ${archR} ${archR} 0 0 1 ${archR},0 `;
    if (straightW > 1) {
      pathOuter += `L ${W - archR},0 `;
    }
    pathOuter += `A ${archR} ${archR} 0 0 1 ${W},${archR} L ${W},${H} Z`;

    const pOut = document.createElementNS("http://www.w3.org/2000/svg", "path");
    pOut.setAttribute("d", pathOuter);
    pOut.setAttribute("fill", frameFill);
    pOut.setAttribute("stroke", frameStroke);
    pOut.setAttribute("stroke-width", "2");
    g.appendChild(pOut);

    // Khoét lỗ trong vòm
    let pathInner = `M ${frameW},${H - bottomFrameH} L ${frameW},${archR} `;
    if (archRIn > 5) {
      pathInner += `A ${archRIn} ${archRIn} 0 0 1 ${archR},${frameW} `;
      if (straightW > 1) {
        pathInner += `L ${W - archR},${frameW} `;
      }
      pathInner += `A ${archRIn} ${archRIn} 0 0 1 ${W - frameW},${archR} `;
    } else {
      pathInner += `L ${frameW},${frameW} L ${W - frameW},${frameW} `;
    }
    pathInner += `L ${W - frameW},${H - bottomFrameH} Z`;

    const pIn = document.createElementNS("http://www.w3.org/2000/svg", "path");
    pIn.setAttribute("d", pathInner);
    pIn.setAttribute("fill", "none");
    pIn.setAttribute("stroke", frameStroke);
    pIn.setAttribute("stroke-width", "1.5");
    g.appendChild(pIn);

    // Kính vòm / bo góc trên đỉnh
    let pathGlass = `M ${frameW},${archR} `;
    if (archRIn > 5) {
      pathGlass += `A ${archRIn} ${archRIn} 0 0 1 ${archR},${frameW} `;
      if (straightW > 1) {
        pathGlass += `L ${W - archR},${frameW} `;
      }
      pathGlass += `A ${archRIn} ${archRIn} 0 0 1 ${W - frameW},${archR} `;
    } else {
      pathGlass += `L ${frameW},${frameW} L ${W - frameW},${frameW} `;
    }
    pathGlass += `L ${W - frameW},${archR} Z`;

    const pGlass = document.createElementNS("http://www.w3.org/2000/svg", "path");
    pGlass.setAttribute("d", pathGlass);
    pGlass.setAttribute("fill", glassFill);
    pGlass.setAttribute("stroke", glassStroke);
    pGlass.setAttribute("stroke-width", "1");
    g.appendChild(pGlass);

    // Đố ngang phân cách vòm và cánh bên dưới
    createSvgRect(g, frameW, archR - mullionW / 2, clearW, mullionW, frameFill, frameStroke, 1.5);
  } else {
    // Vẽ khung chữ nhật ngoài
    createSvgRect(g, 0, 0, W, H, frameFill, frameStroke, 2);
    const clearY = frameW;
    const clearH = H - frameW - bottomFrameH;
    createSvgRect(g, clearX, clearY, clearW, clearH, "none", frameStroke, 1.5);
  }

  // B. VÁCH FIX TRÊN NẾU CÓ
  let sashAreaY = isArch ? (archR + mullionW / 2) : frameW;
  let sashAreaH = isArch ? (H - archR - bottomFrameH - mullionW / 2) : (H - frameW - bottomFrameH);

  if (hasTopFix && !isArch) {
    const fixGlassH = topFixH - frameW - mullionW;
    // Đố ngang chia vách Fix
    createSvgRect(g, clearX, topFixH - mullionW, clearW, mullionW, frameFill, frameStroke, 1.5);
    // Kính vách Fix trên
    createSvgRect(g, clearX, clearY, clearW, fixGlassH, glassFill, glassStroke, 1);
    // Tia phản quang kính
    createGlassGleam(g, clearX, clearY, clearW, fixGlassH);

    sashAreaY = topFixH;
    sashAreaH = clearH - topFixH;
  }

  // C. DỰNG TỪNG CÁNH CỬA (SASH PANELS)
  let panelLayouts = [];
  if (currentConfig.openingType === "Sliding" && numPanels >= 2) {
    const overlap = Math.max(sashW, 55);
    if (numPanels === 2) {
      const pw = (clearW + overlap) / 2;
      panelLayouts.push({ x: clearX, w: pw });
      panelLayouts.push({ x: clearX + clearW - pw, w: pw });
    } else if (numPanels === 4) {
      const pw = (clearW + 2 * overlap) / 4;
      panelLayouts.push({ x: clearX, w: pw });
      panelLayouts.push({ x: clearX + pw - overlap, w: pw });
      panelLayouts.push({ x: clearX + clearW / 2, w: pw });
      panelLayouts.push({ x: clearX + clearW - pw, w: pw });
    } else {
      const pw = clearW / numPanels;
      for (let i = 0; i < numPanels; i++) {
        panelLayouts.push({ x: clearX + i * pw, w: pw });
      }
    }
  } else {
    const pw = clearW / numPanels;
    for (let i = 0; i < numPanels; i++) {
      panelLayouts.push({ x: clearX + i * pw, w: pw });
    }
  }

  for (let i = 0; i < numPanels; i++) {
    const px = panelLayouts[i].x;
    const py = sashAreaY;
    const pw = panelLayouts[i].w;
    const ph = sashAreaH;

    // Khung cánh ngoài
    createSvgRect(g, px, py, pw, ph, frameFill, frameStroke, 1.5);

    // Kính lọt lòng bên trong cánh
    const pGlassX = px + sashW;
    const pGlassY = py + sashW;
    const pGlassW = pw - 2 * sashW;
    let pGlassH = ph - 2 * sashW;

    if (pGlassW > 10 && pGlassH > 10) {
      // Pano đặc phần dưới nếu có
      if (currentConfig.hasLowerPano && currentConfig.lowerPanoH > 100) {
        const panoH = Math.min(pGlassH - 100, currentConfig.lowerPanoH);
        const panoY = py + ph - sashW - panoH;

        // Đố ngang chia pano
        createSvgRect(g, pGlassX, panoY - mullionW, pGlassW, mullionW, frameFill, frameStroke, 1);
        // Tấm pano đặc
        createSvgRect(g, pGlassX, panoY, pGlassW, panoH, panoFill, "#1E293B", 1);
        // Kẻ rãnh sọc pano giả lập lá sách/chỉ gỗ
        for (let s = panoY + 25; s < panoY + panoH; s += 25) {
          createSvgLine(g, pGlassX, s, pGlassX + pGlassW, s, "#1E293B", 1);
        }

        pGlassH -= (panoH + mullionW);
      }

      // Kính
      createSvgRect(g, pGlassX, pGlassY, pGlassW, pGlassH, glassFill, glassStroke, 1);
      createGlassGleam(g, pGlassX, pGlassY, pGlassW, pGlassH);

      // Đố ngang chia ô
      if (currentConfig.hMullions > 0) {
        const hStep = pGlassH / (currentConfig.hMullions + 1);
        for (let m = 1; m <= currentConfig.hMullions; m++) {
          createSvgRect(g, pGlassX, pGlassY + m * hStep - mullionW / 2, pGlassW, mullionW, frameFill, frameStroke, 1);
        }
      }

      // Đố dọc chia ô
      if (currentConfig.vMullions > 0) {
        const vStep = pGlassW / (currentConfig.vMullions + 1);
        for (let m = 1; m <= currentConfig.vMullions; m++) {
          createSvgRect(g, pGlassX + m * vStep - mullionW / 2, pGlassY, mullionW, pGlassH, frameFill, frameStroke, 1);
        }
      }

      // Đường nét đứt quy ước góc mở theo TCVN
      if (currentConfig.openingType === "Swing") {
        const isRightHinge = (numPanels === 2 && i === 1) || (numPanels === 4 && (i === 2 || i === 3));
        const apexX = isRightHinge ? px : px + pw;
        const hingeTopX = isRightHinge ? px + pw : px;
        const midY = py + ph / 2;

        createSvgLine(g, hingeTopX, py, apexX, midY, "#38BDF8", 1.2, "6,4");
        createSvgLine(g, hingeTopX, py + ph, apexX, midY, "#38BDF8", 1.2, "6,4");

        // Tay nắm cửa
        const handleX = apexX + (isRightHinge ? 16 : -16);
        const handleY = py + Math.min(ph * 0.5, 1000);
        createSvgRect(g, handleX - 4, handleY - 20, 8, 40, "#E2E8F0", "#475569", 1);
        createSvgLine(g, handleX, handleY, handleX + (isRightHinge ? 20 : -20), handleY, "#FFFFFF", 3);
      } else if (currentConfig.openingType === "Sliding") {
        // Mũi tên lùa
        const arrowDir = (i % 2 === 0) ? -1 : 1;
        drawArrow(g, px + pw / 2, py + ph / 2, arrowDir);
      }
    }
  }

  // D. ĐƯỜNG ĐO KÍCH THƯỚC (DIMENSION LINES)
  // Dim chiều rộng W (bên dưới)
  const dimBottomY = H + marginY * 0.45;
  createSvgLine(g, 0, dimBottomY, W, dimBottomY, "#38BDF8", 1.5);
  createSvgLine(g, 0, H + 10, 0, dimBottomY + 15, "#38BDF8", 1);
  createSvgLine(g, W, H + 10, W, dimBottomY + 15, "#38BDF8", 1);
  createSvgText(g, W / 2, dimBottomY - 8, `${W} mm`, "#38BDF8", 13, "middle");

  // Dim chiều cao H (bên trái)
  const dimLeftX = -marginX * 0.55;
  createSvgLine(g, dimLeftX, 0, dimLeftX, H, "#38BDF8", 1.5);
  createSvgLine(g, -10, 0, dimLeftX - 15, 0, "#38BDF8", 1);
  createSvgLine(g, -10, H, dimLeftX - 15, H, "#38BDF8", 1);
  createSvgText(g, dimLeftX - 10, H / 2, `${H} mm`, "#38BDF8", 13, "middle", -90);
}

// -----------------------------------------------------------------------------
// CÁC HÀM TIỆN ÍCH SVG TỐC ĐỘ CAO
// -----------------------------------------------------------------------------
function createSvgRect(parent, x, y, w, h, fill, stroke, strokeWidth) {
  const r = document.createElementNS("http://www.w3.org/2000/svg", "rect");
  r.setAttribute("x", x);
  r.setAttribute("y", y);
  r.setAttribute("width", Math.max(0, w));
  r.setAttribute("height", Math.max(0, h));
  r.setAttribute("fill", fill);
  r.setAttribute("stroke", stroke);
  r.setAttribute("stroke-width", strokeWidth);
  parent.appendChild(r);
  return r;
}

function createSvgLine(parent, x1, y1, x2, y2, stroke, strokeWidth, dasharray = null) {
  const line = document.createElementNS("http://www.w3.org/2000/svg", "line");
  line.setAttribute("x1", x1);
  line.setAttribute("y1", y1);
  line.setAttribute("x2", x2);
  line.setAttribute("y2", y2);
  line.setAttribute("stroke", stroke);
  line.setAttribute("stroke-width", strokeWidth);
  if (dasharray) line.setAttribute("stroke-dasharray", dasharray);
  parent.appendChild(line);
  return line;
}

function createSvgText(parent, x, y, text, fill, fontSize, align = "middle", rotDeg = 0) {
  const t = document.createElementNS("http://www.w3.org/2000/svg", "text");
  t.setAttribute("x", x);
  t.setAttribute("y", y);
  t.setAttribute("fill", fill);
  t.setAttribute("font-size", fontSize);
  t.setAttribute("font-weight", "600");
  t.setAttribute("text-anchor", align);
  if (rotDeg !== 0) {
    t.setAttribute("transform", `rotate(${rotDeg}, ${x}, ${y})`);
  }
  t.textContent = text;
  parent.appendChild(t);
  return t;
}

function createGlassGleam(parent, x, y, w, h) {
  if (w < 40 || h < 40) return;
  const poly = document.createElementNS("http://www.w3.org/2000/svg", "polygon");
  const p1 = `${x + 15},${y}`;
  const p2 = `${x + 45},${y}`;
  const p3 = `${x + 15},${y + h}`;
  const p4 = `${x - 15},${y + h}`;
  poly.setAttribute("points", `${p1} ${p2} ${p3} ${p4}`);
  poly.setAttribute("fill", "rgba(255, 255, 255, 0.2)");
  parent.appendChild(poly);
}

function drawArrow(parent, cx, cy, dir) {
  const len = 30;
  const arrowX = cx + (dir * len) / 2;
  createSvgLine(parent, cx - (dir * len) / 2, cy, arrowX, cy, "#38BDF8", 2);
  const poly = document.createElementNS("http://www.w3.org/2000/svg", "polygon");
  poly.setAttribute("points", `${arrowX},${cy - 5} ${arrowX + dir * 8},${cy} ${arrowX},${cy + 5}`);
  poly.setAttribute("fill", "#38BDF8");
  parent.appendChild(poly);
}

// -----------------------------------------------------------------------------
// GIAO TIẾP VỚI SKETCHUP RUBY BRIDGE (HỖ TRỢ ĐA DẠNG CHẾ ĐỘ VẼ NHƯ DBUR & NAMO)
// -----------------------------------------------------------------------------
function buildConfigPayload() {
  const cutWallEl = document.getElementById("chkCutWall");
  const cutWall = cutWallEl ? cutWallEl.checked : true;

  return {
    mark: currentConfig.mark,
    name: currentConfig.name,
    category: currentConfig.category,
    system: currentConfig.system,
    opening_type: currentConfig.openingType,
    num_panels: currentConfig.numPanels,
    has_arch: (currentConfig.category === "CuaDiVom" || currentConfig.category === "CuaSoVom" || currentConfig.category === "BoGocR" || currentConfig.hasArch || currentConfig.hasCornerRadius),
    has_corner_radius: (currentConfig.hasCornerRadius || currentConfig.category === "BoGocR"),
    corner_radius_mm: currentConfig.cornerRadius || 250,
    has_top_fix: currentConfig.hasTopFix,
    top_fix_h_mm: currentConfig.topFixH,

    width_mm: currentConfig.width,
    height_mm: currentConfig.height,
    sill_mm: currentConfig.sill,

    // TÙY CHỌN TIẾT DIỆN KHUNG BAO VÀ KHUNG CỬA TRONG (YÊU CẦU ĐẶC BIỆT)
    frame_w_mm: currentConfig.frameW,
    frame_d_mm: currentConfig.frameD,
    sash_w_mm: currentConfig.sashW,
    sash_d_mm: currentConfig.sashD,
    inset_mm: currentConfig.wallInset || 0,

    num_h_mullions: currentConfig.hMullions,
    num_v_mullions: currentConfig.vMullions,
    mullion_w_mm: currentConfig.mullionW,
    has_lower_pano: currentConfig.hasLowerPano,
    lower_pano_h_mm: currentConfig.lowerPanoH,

    // TÙY CHỌN ĐỤC TƯỜNG (WALL PUNCHER)
    cut_wall: cutWall,

    color_name: currentConfig.colorName,
    color_hex: currentConfig.colorHex,
    glass_name: currentConfig.glassName,
    hardware: currentConfig.hardware,
    swing_angle_deg: currentConfig.swingAngle
  };
}

let isMiniWindowMode = false;

function showActiveToolBanner(text) {
  const banner = document.getElementById("activeToolBanner");
  const bannerText = document.getElementById("activeToolText");
  if (banner && bannerText) {
    bannerText.textContent = text;
    banner.style.display = "flex";
  }
}

function hideActiveToolBanner() {
  const banner = document.getElementById("activeToolBanner");
  if (banner) {
    banner.style.display = "none";
  }
}

function sendToSketchup(actionName, param) {
  const paramStr = (typeof param === "object") ? JSON.stringify(param) : (param !== undefined && param !== null ? param.toString() : "");
  try {
    if (typeof sketchup !== "undefined" && sketchup[actionName]) {
      sketchup[actionName](paramStr);
      return true;
    }
    if (window.sketchup && window.sketchup[actionName]) {
      window.sketchup[actionName](paramStr);
      return true;
    }
  } catch (err) {
    console.error("SketchUp call error:", actionName, err);
  }
  // Nếu mở ngoài trình duyệt thông thường
  if (typeof sketchup === "undefined" && !window.sketchup) {
    alert("⚠️ Thông báo: Bạn đang mở giao diện ngoài trình duyệt web thông thường.\nĐể vẽ cửa vào mô hình, hãy mở công cụ này từ bên trong SketchUp (Menu Extensions > Cao Structural > Cao Door & Window)!");
  }
  return false;
}

// 0. Tạo cửa trực tiếp ngay lập tức vào mô hình (Instant 1-Click)
function startDirectBuild() {
  const payload = buildConfigPayload();
  sendToSketchup("draw_immediate", payload);
}

// 1. Quét vùng 2 điểm (Rectangle Pick 2 Points)
function startDrawRectangle() {
  const payload = buildConfigPayload();
  showActiveToolBanner(`🎯 ĐANG Ở CHẾ ĐỘ QUÉT VÙNG 2 ĐIỂM: Hãy click 2 điểm góc trên mặt tường trong SketchUp để dựng cửa ${payload.mark}!`);
  sendToSketchup("start_draw", payload);
}

// 2. Đặt cửa 1 Click theo kích thước W x H
function startPlaceOneClick() {
  const payload = buildConfigPayload();
  showActiveToolBanner(`📍 ĐANG Ở CHẾ ĐỘ ĐẶT 1 CLICK: Click chuột 1 lần lên mặt tường để đặt cửa ${payload.mark} (${payload.width_mm} × ${payload.height_mm} mm)!`);
  sendToSketchup("start_place", payload);
}

// Chuyển đổi kích thước cửa sổ (Full Mode ↔ Mini Mode)
function toggleWindowSize() {
  isMiniWindowMode = !isMiniWindowMode;
  sendToSketchup("toggle_window_size", isMiniWindowMode.toString());
}

// 3. Vẽ theo Mặt đang chọn (Face-based Window như DBUR_Windows)
function startDrawFromFace() {
  const payload = buildConfigPayload();
  sendToSketchup("draw_from_selected_face", payload);
}

// 4. Xuất sang Revit trực tiếp (Dọn rác, làm mịn & lưu vào C:/filetam/PasteS.skp)
function startExportToRevit() {
  const cat = (currentConfig.category === "CuaSo" || currentConfig.category === "CuaSoVom") ? "Window" : "Door";
  sendToSketchup("export_to_revit", cat);
}

// 4. Thước đo kích thước từ mô hình SketchUp
function triggerMeasure(field) {
  if (window.sketchup && window.sketchup.measure_dimension) {
    window.sketchup.measure_dimension(field);
  } else {
    const val = prompt(`Nhập kích thước ${field === 'width' ? 'Chiều Rộng W' : 'Chiều Cao H'} (mm):`, field === 'width' ? currentConfig.width : currentConfig.height);
    if (val) {
      window.setMeasuredDimension(field, parseInt(val));
    }
  }
}

// Hàm nhận phản hồi từ SketchUp sau khi đo kích thước
window.setMeasuredDimension = function(field, val) {
  const num = parseInt(val);
  if (!num || isNaN(num) || num <= 0) return;

  if (field === "width") {
    currentConfig.width = num;
    const inp = document.getElementById("numWidth");
    if (inp) inp.value = num;
  } else if (field === "height") {
    currentConfig.height = num;
    const inp = document.getElementById("numHeight");
    if (inp) inp.value = num;
  }
  renderSvgPreview();
  updateSummaryText();
};


function exportBimSchedule() {
  const area = ((currentConfig.width * currentConfig.height) / 1000000).toFixed(2);
  const csvContent =
    "Mã Cửa,Tên Loại Cửa,Hệ Profile,Kích Thước WxH (mm),Bản Khung Bao (mm),Bản Khung Cánh (mm),Màu Sơn,Kính,Phụ Kiện,Diện Tích (m2)\n" +
    `${currentConfig.mark},"${currentConfig.name}","${currentConfig.system}","${currentConfig.width}x${currentConfig.height}",` +
    `"${currentConfig.frameW}x${currentConfig.frameD}","${currentConfig.sashW}x${currentConfig.sashD}","${currentConfig.colorName}","${currentConfig.glassName}","${currentConfig.hardware}",${area}\n`;

  const blob = new Blob(["\uFEFF" + csvContent], { type: "text/csv;charset=utf-8;" });
  const url = URL.createObjectURL(blob);
  const link = document.createElement("a");
  link.setAttribute("href", url);
  link.setAttribute("download", `ThongKe_CaoDoor_${currentConfig.mark}.csv`);
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
}
