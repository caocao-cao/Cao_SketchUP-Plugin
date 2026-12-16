# ==============================================================================
# CAO DOOR & WINDOW - SKETCHUP EXTENSION LOADER
# Chuẩn đăng ký SketchupExtension tương thích mọi phiên bản SketchUp (2017 - 2024+)
# ==============================================================================

require 'sketchup.rb'
require 'extensions.rb'

module CaoStructural
  module SmartDoor
    unless file_loaded?(__FILE__)
      ext = SketchupExtension.new(
        "Cao Door & Window",
        File.join(File.dirname(__FILE__), "cao_smart_door", "main.rb")
      )

      ext.description = "Hệ Cửa Thông Minh 3D & 1-Click Xuất sang Revit (Paste Door, Window, Generic Model siêu tốc, khử sạch lưới nét rác)."
      ext.version     = "1.2.0"
      ext.creator     = "Cao Structural & Revit Addin Team"
      ext.copyright   = "2026 Cao Structural. All rights reserved."

      Sketchup.register_extension(ext, true)
      file_loaded?(__FILE__)
    end
  end
end
