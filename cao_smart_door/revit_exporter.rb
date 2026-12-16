# ==============================================================================
# BỘ CÔNG CỤ TỐI ƯU HÓA MÔ HÌNH SKETCHUP CHO REVIT (CAO STRUCTURAL TOOLS)
# XỬ LÝ SIÊU TỐC (< 1s) - LÀM MỊN KHỐI TRỤ/ỐNG/MẶT CONG - KHỬ SẠCH LƯỚI NÉT RÁC
#
# 1. Khử sạch toàn bộ lưới nét tam giác, đa giác bên trong (mesh triangulations).
# 2. Làm mịn bề mặt cong (ống nước, bình nước, trụ, vòm) bằng Soften + Smooth + Hidden.
# 3. GIỮ NGUYÊN NÉT BO VIỀN CHÍNH (silhouette và các góc gờ sắc nét > 60 độ).
# 4. TUYỆT ĐỐI BẢO TOÀN CURVES: Giữ nguyên đường tròn, cung cong (không explode curve).
# 5. Làm tròn số học thông minh chuẩn kiến trúc (200.1 -> 200, 1998 -> 2000).
# 6. Xuất song song PasteS.obj (khử sạch lưới nét trên Revit 2022-2026) & PasteS.skp dự phòng.
# ==============================================================================

require 'sketchup.rb'
require 'set'
require 'json'

module CaoStructural
  module RevitPrep
    extend self

    # Ngưỡng cosine: cos(60°) = 0.5. Mọi góc gập bề mặt < 60° đều được làm mịn và ẩn nét rác
    COS_SMOOTH_THRESHOLD = 0.50

    # Hàm làm tròn kích thước thông minh chuẩn mô-đun kiến trúc
    # Ví dụ: 200.1 -> 200, 1998 -> 2000, 2002 -> 2000, 899 -> 900
    def smart_round(val_mm)
      return 0 if val_mm.nil? || val_mm <= 0
      int_val = val_mm.round
      mod10 = int_val % 10
      if mod10 == 8 || mod10 == 9
        int_val + (10 - mod10)
      elsif mod10 == 1 || mod10 == 2
        int_val - mod10
      else
        int_val
      end
    end

    def run_clean_and_export(silent: false, category_hint: nil)
      model = Sketchup.active_model
      unless model
        UI.messagebox("Không tìm thấy mô hình SketchUp đang mở!") unless silent
        return false
      end

      # Bắt đầu Operation có vô hiệu hóa UI update tạm thời để tốc độ tối đa
      model.start_operation("Tối Ưu & Xuất Sang Revit", true, false, true)

      begin
        visited_defs = Set.new
        sel = model.selection

        # 1. Tối ưu hóa siêu tốc hình học (Làm mịn khối cong & ẩn toàn bộ lưới nét đa giác)
        if sel.empty?
          clean_entities_fast(model.active_entities, visited_defs)
        else
          # Xử lý nhanh các entity được chọn
          sel.to_a.each do |ent|
            next unless ent.valid?
            if ent.is_a?(Sketchup::Group)
              clean_entities_fast(ent.entities, visited_defs)
            elsif ent.is_a?(Sketchup::ComponentInstance)
              defn = ent.definition
              if defn && !visited_defs.include?(defn)
                visited_defs.add(defn)
                clean_entities_fast(defn.entities, visited_defs)
              end
            elsif ent.is_a?(Sketchup::Edge)
              smooth_single_edge(ent)
            end
          end
        end

        # 2. Xuất siêu tốc ra C:/filetam/PasteS.obj + PasteS.skp + PasteS.json
        export_info = export_to_paste_files(model, category_hint)

        model.commit_operation

        if export_info && !silent
          scope_text = export_info[:is_selection] ? "Chỉ đối tượng được chọn" : "Toàn bộ mô hình (Chưa chọn đối tượng nào)"
          msg = "⚡ ĐÃ TỐI ƯU SIÊU TỐC & XUẤT XONG CHO REVIT!\n\n" +
                "• Phạm vi xuất: #{scope_text}\n" +
                "• Tên đối tượng: #{export_info[:name]}\n" +
                "• Kích thước: #{export_info[:width]} × #{export_info[:depth]} × #{export_info[:height]} mm (Đã làm tròn chẵn mm)\n" +
                "• Category mục tiêu: #{export_info[:category]}\n" +
                "• Đã khử toàn bộ lưới nét tam giác/đa giác nội tại\n" +
                "• Đã làm mịn hoàn hảo mặt cong khối trụ, bồn nước, ống nước\n" +
                "• Giữ nguyên vẹn nét bo viền chính sắc nét (Silhouettes)\n" +
                "• Đã lưu: C:/filetam/PasteS.obj & PasteS.skp\n\n" +
                "👉 Hãy chuyển sang Revit, trên thanh Ribbon chọn 'Paste SketchUP':\n" +
                "   Bấm Paste Door / Paste Window / Paste Generic để dán ngay!"
          UI.messagebox(msg)
        end

        return true
      rescue => e
        model.abort_operation
        UI.messagebox("Lỗi khi xử lý: #{e.message}\n#{e.backtrace.first}") unless silent
        return false
      end
    end

    # Hàm tối ưu hóa cạnh siêu tốc không dùng lượng giác nặng
    def clean_entities_fast(entities, visited_defs)
      return unless entities

      # Xóa điểm gióng và đường gióng rác
      cpoints = entities.grep(Sketchup::ConstructionPoint).select(&:valid?)
      entities.erase_entities(cpoints) unless cpoints.empty? rescue nil

      clines = entities.grep(Sketchup::ConstructionLine).select(&:valid?)
      entities.erase_entities(clines) unless clines.empty? rescue nil

      # Xử lý toàn bộ Edges: Làm mịn bề mặt & chỉ giữ nét bo viền ngoài
      edges = entities.grep(Sketchup::Edge).select(&:valid?)
      edges.each do |edge|
        smooth_single_edge(edge)
      end

      # Đệ quy xuống các group và component con
      entities.each do |ent|
        next unless ent.valid?
        if ent.is_a?(Sketchup::Group)
          clean_entities_fast(ent.entities, visited_defs)
        elsif ent.is_a?(Sketchup::ComponentInstance)
          defn = ent.definition
          if defn && !visited_defs.include?(defn)
            visited_defs.add(defn)
            clean_entities_fast(defn.entities, visited_defs)
          end
        end
      end
    end

    def smooth_single_edge(edge)
      return unless edge && edge.valid?
      faces = edge.faces
      if faces.size == 2
        f1, f2 = faces[0], faces[1]
        return unless f1.valid? && f2.valid?

        # Vector dot product nội tại của SketchUp C++ (cực nhanh, microsecond)
        dot = f1.normal.dot(f2.normal)

        # Nếu hai mặt phẳng cùng hướng hoặc góc giữa 2 mặt < 60 độ (mặt cong bồn nước, trụ, ống tròn)
        if dot > COS_SMOOTH_THRESHOLD
          edge.soft = true
          edge.smooth = true
          edge.hidden = true
        else
          # Góc sắc nét (> 60 độ như mép gờ, cạnh hộp chữ nhật): Giữ nét viền rõ
          edge.soft = false
          edge.smooth = false
          edge.hidden = false
        end
      elsif faces.size == 1
        # Cạnh biên mép hở / viền ngoài hình thể: Luôn hiển thị nét viền chính
        edge.soft = false
        edge.smooth = false
        edge.hidden = false
      end
    rescue => _
    end

    def export_to_paste_files(model, category_hint)
      target_dir = "C:/filetam"
      Dir.mkdir(target_dir) unless File.directory?(target_dir)

      obj_path = File.join(target_dir, "PasteS.obj")
      skp_path = File.join(target_dir, "PasteS.skp")
      json_path = File.join(target_dir, "PasteS.json")

      [obj_path, skp_path, json_path].each do |p|
        File.delete(p) if File.exist?(p) rescue nil
      end

      compat_ver = get_compat_version
      sel = model.selection

      bounds = Geom::BoundingBox.new
      obj_name = "Model"
      materials_set = Set.new

      # 1. Thu thập BoundingBox và danh sách vật liệu
      if sel.empty?
        bounds = model.bounds
        obj_name = File.basename(model.path, ".*") rescue "Model"
        obj_name = "Model" if obj_name.empty?
        model.materials.each { |m| materials_set.add(m.name) }
      else
        valid_sel = sel.to_a.select(&:valid?)
        valid_sel.each do |e|
          bounds.add(e.bounds)
          collect_materials(e, materials_set)
        end
        if valid_sel.size == 1 && (valid_sel[0].is_a?(Sketchup::Group) || valid_sel[0].is_a?(Sketchup::ComponentInstance))
          defn = get_definition(valid_sel[0])
          obj_name = valid_sel[0].name.to_s.empty? ? defn.name : valid_sel[0].name
        else
          obj_name = "Group_Export"
        end
      end

      # 2. Xuất file OBJ Native (Khử 100% lưới nét tam giác/đa giác, tạo Phong Shading mượt mà trên Revit)
      has_sel = !sel.empty?
      begin
        obj_options = {
          :selectionset_only  => has_sel,     # Chuẩn API SketchUp: Chỉ xuất riêng đối tượng được chọn
          :triangulated_faces => false,
          :doublesided_faces  => false,
          :edges              => false,       # Tuyệt đối không xuất cạnh nét lưới
          :texture_maps       => true,
          :swap_yz            => false,
          :units              => "m",         # Chuẩn mét (Revit import CustomScale = 1000.0 sang milimet)
          :show_summary       => false
        }
        model.export(obj_path, obj_options)
      rescue => _
        # Nếu model.export có options không hỗ trợ, chỉ xuất toàn bộ nếu người dùng không chọn gì
        if !has_sel
          begin
            model.export(obj_path, false)
          rescue => _
          end
        else
          # Người dùng chọn riêng lẻ: Xóa file obj lỗi để Revit dùng file SKP riêng lẻ đã lưu
          File.delete(obj_path) if File.exist?(obj_path) rescue nil
        end
      end

      # 3. Xuất file SKP Native (Bản dự phòng chuẩn 100% - CHỈ XUẤT ĐỐI TƯỢNG ĐƯỢC CHỌN)
      if sel.empty?
        save_model_compat(model, skp_path, compat_ver)
      else
        valid_sel = sel.to_a.select(&:valid?)
        if valid_sel.size == 1 && (valid_sel[0].is_a?(Sketchup::Group) || valid_sel[0].is_a?(Sketchup::ComponentInstance))
          defn = get_definition(valid_sel[0])
          save_defn_compat(defn, skp_path, compat_ver)
        else
          temp_grp = model.active_entities.add_group(valid_sel)
          defn = get_definition(temp_grp)
          save_defn_compat(defn, skp_path, compat_ver)
          temp_grp.explode rescue nil
        end
      end

      # 4. Làm tròn kích thước chẵn nguyên mm chuẩn kiến trúc (200.1 -> 200, 1998 -> 2000)
      width_mm  = smart_round(bounds.width * 25.4)
      depth_mm  = smart_round(bounds.height * 25.4)
      height_mm = smart_round(bounds.depth * 25.4)
      cat = category_hint
      if cat.nil? || cat.empty?
        name_lower = obj_name.to_s.downcase
        if name_lower.include?("door") || name_lower.include?("cửa đi") || name_lower.include?("xingfa")
          cat = "Door"
        elsif name_lower.include?("win") || name_lower.include?("cửa sổ")
          cat = "Window"
        else
          cat = "Generic"
        end
      end

      # Cửa đi (Door) mặc định bậu cửa bằng 0 mm. Cửa sổ (Window) mặc định 800 mm
      sill_mm = (cat == "Door") ? 0 : 800
      if bounds.min.z > 0.001
        sill_calc = smart_round(bounds.min.z * 25.4)
        if cat == "Door"
          sill_mm = sill_calc if sill_calc >= 0 && sill_calc <= 500
        else
          sill_mm = sill_calc if sill_calc >= 100 && sill_calc <= 2500
        end
      end

      meta = {
        "name" => obj_name,
        "width_mm" => width_mm,
        "depth_mm" => depth_mm,
        "height_mm" => height_mm,
        "sill_height_mm" => sill_mm,
        "materials" => materials_set.to_a,
        "export_time" => Time.now.strftime("%Y-%m-%d %H:%M:%S"),
        "category" => cat
      }

      File.open(json_path, "w:UTF-8") do |f|
        f.write(JSON.pretty_generate(meta))
      end rescue nil

      if File.exist?(obj_path) || File.exist?(skp_path)
        {
          name: obj_name,
          width: width_mm,
          depth: depth_mm,
          height: height_mm,
          category: cat,
          is_selection: has_sel
        }
      else
        false
      end
    rescue => e
      UI.messagebox("Không thể ghi file vào #{target_dir}:\n#{e.message}")
      false
    end

    def get_compat_version
      if defined?(Sketchup::Model::VERSION_2017)
        Sketchup::Model::VERSION_2017
      elsif defined?(Sketchup::Model::VERSION_2014)
        Sketchup::Model::VERSION_2014
      elsif defined?(Sketchup::Model::VERSION_8)
        Sketchup::Model::VERSION_8
      else
        nil
      end
    end

    def save_model_compat(model, path, ver)
      if ver && model.method(:save_copy).parameters.size >= 2
        model.save_copy(path, ver)
      else
        model.save_copy(path)
      end
    end

    def save_defn_compat(defn, path, ver)
      if ver && defn.method(:save_as).parameters.size >= 2
        defn.save_as(path, ver)
      else
        defn.save_as(path)
      end
    end

    def get_definition(entity)
      return nil unless entity && entity.valid?
      if entity.is_a?(Sketchup::ComponentInstance)
        entity.definition
      elsif entity.is_a?(Sketchup::Group)
        if entity.respond_to?(:definition)
          entity.definition
        else
          entity.entities.parent
        end
      else
        nil
      end
    end

    def collect_materials(entity, set)
      return unless entity && entity.valid?
      set.add(entity.material.name) if entity.respond_to?(:material) && entity.material
      if entity.respond_to?(:entities)
        entity.entities.each { |child| collect_materials(child, set) }
      elsif entity.respond_to?(:definition) && entity.definition
        entity.definition.entities.each { |child| collect_materials(child, set) }
      end
    rescue => _
    end

  end
end
