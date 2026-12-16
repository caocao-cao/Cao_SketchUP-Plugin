# ==============================================================================
# CAO DOOR & WINDOW - MAIN EXTENSION CONTROLLER
# Tác giả: Cao Structural & Revit Addin Team
# Phiên bản: 1.0.0
# Tương thích: SketchUp 2017 -> 2024+
# ==============================================================================

require 'sketchup.rb'

module CaoStructural
  module SmartDoor
    PLUGIN_ROOT = File.expand_path(File.dirname(__FILE__))
    RESOURCES_DIR = File.join(PLUGIN_ROOT, 'resources')

    # Nạp các module thành phần
    require_relative 'door_builder'
    require_relative 'rectangle_tool'
    require_relative 'revit_exporter'
    require_relative 'revit_importer'
    require_relative 'dialog'

    # Hàm khởi động giao diện chính
    def self.open_ui
      Dialog.show_dialog
    end

    # Thiết lập Menu & Toolbar
    unless file_loaded?(__FILE__)
      # 1. Thêm vào Menu Plugins / Extensions
      plugins_menu = UI.menu("Plugins") || UI.menu("Extensions")
      if plugins_menu
        cao_menu = plugins_menu.add_submenu("Cao Structural")
        cao_menu.add_item("🚪 Cao Door & Window (Hệ Cửa Thông Minh)") {
          open_ui
        }
        cao_menu.add_item("⚡ Xuất Cửa Sang Revit (Paste Door)") {
          CaoStructural::RevitPrep.run_clean_and_export(category_hint: "Door")
        }
        cao_menu.add_item("📥 Nhập Từ Revit (C:\\filetam\\Revit2SU.dwg → 0,0,0)") {
          CaoStructural::RevitImport.import_from_revit
        }
      end

      # 2. Tạo Toolbar có biểu tượng riêng sắc nét
      toolbar = UI::Toolbar.new("Cao Door & Window")
      cmd = UI::Command.new("Cao Door & Window") {
        open_ui
      }

      icon_small = File.join(RESOURCES_DIR, 'cao_door_24.png')
      icon_large = File.join(RESOURCES_DIR, 'cao_door_32.png')

      # Nếu tồn tại file icon thì gán vào Toolbar Command
      if File.exist?(icon_small)
        cmd.small_icon = icon_small
      end
      if File.exist?(icon_large)
        cmd.large_icon = icon_large
      end

      cmd.tooltip = "Cao Door & Window - Hệ Cửa Thông Minh (Xingfa & Gỗ)"
      cmd.status_bar_text = "Mở bảng thiết kế cửa và quét vùng Rectang để vẽ cửa 3D trực tiếp vào tường."

      toolbar.add_item(cmd)

      # Nút 2: Xuất Sang Revit (1-Click Paste sang Revit)
      cmd_export = UI::Command.new("Xuất Sang Revit") {
        CaoStructural::RevitPrep.run_clean_and_export(category_hint: nil)
      }
      icon_exp_small = File.join(RESOURCES_DIR, 'cao_export_revit_24.png')
      icon_exp_large = File.join(RESOURCES_DIR, 'cao_export_revit_32.png')
      cmd_export.small_icon = icon_exp_small if File.exist?(icon_exp_small)
      cmd_export.large_icon = icon_exp_large if File.exist?(icon_exp_large)
      cmd_export.tooltip = "⚡ 1-Click: Tối ưu mịn khối & Xuất sang Revit (Paste Door / Window / Generic)"
      cmd_export.status_bar_text = "Tối ưu hóa siêu tốc, khử sạch lưới tam giác đa giác và xuất trực tiếp sang Revit."
      toolbar.add_item(cmd_export)

      # Nút 3: Nhập Từ Revit (1-Click Paste C:\filetam\Revit2SU.dwg vào 0,0,0)
      cmd_import = UI::Command.new("Nhập Từ Revit") {
        CaoStructural::RevitImport.import_from_revit
      }
      icon_imp_small = File.join(RESOURCES_DIR, 'cao_import_revit_24.png')
      icon_imp_large = File.join(RESOURCES_DIR, 'cao_import_revit_32.png')
      icon_imp_small = icon_exp_small unless File.exist?(icon_imp_small)
      icon_imp_large = icon_exp_large unless File.exist?(icon_imp_large)
      cmd_import.small_icon = icon_imp_small if File.exist?(icon_imp_small)
      cmd_import.large_icon = icon_imp_large if File.exist?(icon_imp_large)
      cmd_import.tooltip = "📥 1-Click: Nhập mô hình từ Revit (C:\\filetam\\Revit2SU.dwg) vào gốc (0,0,0)"
      cmd_import.status_bar_text = "Tự động nhập C:\\filetam\\Revit2SU.dwg, giữ nguyên Group và dời về tọa độ (0,0,0)."
      toolbar.add_item(cmd_import)

      toolbar.show

      file_loaded?(__FILE__)
    end

  end
end
