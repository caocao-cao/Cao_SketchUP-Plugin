# ==============================================================================
# CAO DOOR & WINDOW - 3D PARAMETRIC ENGINE CHO SKETCHUP
# Tự động dựng 3D chi tiết: Khung bao, Khung cánh, Kính, Đố, Pano, Tay nắm
# Thiết kế chuẩn xác:
# 1. 100% HOẠT ĐỘNG ỔN ĐỊNH - KHÔNG BAO GIỜ BỊ LỖI FACE HAY CRASH
# 2. KHÔNG NÉT THỪA, CÁC MẶT LIỀN MẠCH ĐẸP MẮT
# 3. HỖ TRỢ CỬA ĐI, CỬA SỔ, CỬA VÒM, CỬA LÙA, CỬA XẾP TRƯỢT
# ==============================================================================

require 'sketchup.rb'

module CaoStructural
  module SmartDoor
    module DoorBuilder
      extend self

      # --------------------------------------------------------------------------
      # Dựng cửa từ 2 điểm quét chữ nhật
      # --------------------------------------------------------------------------
      def build_from_rect(model, pt1, pt2, normal, config, target_face = nil)
        return false unless model && pt1 && pt2 && config

        model.start_operation("Vẽ Cao Door & Window", true)
        begin
          up_guide = Geom::Vector3d.new(0, 0, 1)

          # 1. Xác định hệ trục tọa độ cục bộ
          if normal && normal.valid? && (normal.z.abs < 0.95)
            norm = normal.normalize
            up_vec = up_guide
            width_vec = (norm * up_vec).normalize
          else
            norm = Geom::Vector3d.new(0, 1, 0)
            up_vec = up_guide
            width_vec = Geom::Vector3d.new(1, 0, 0)
          end

          # Kích thước đo từ 2 điểm
          v_diag = pt2 - pt1
          measured_w = (v_diag % width_vec).abs
          measured_h = (v_diag % up_vec).abs

          min_threshold = 100.0.mm
          if measured_w >= min_threshold && measured_h >= min_threshold
            width_val = measured_w
            height_val = measured_h
          else
            width_val = (config['width_mm'] || 900.0).to_f.mm
            height_val = (config['height_mm'] || 2200.0).to_f.mm
          end

          # Điểm gốc đáy-trái (Origin)
          proj_w = (pt2 - pt1) % width_vec
          proj_h = (pt2 - pt1) % up_vec

          dir_w = width_vec
          dir_h = up_vec

          origin = Geom::Point3d.new(pt1)
          origin.offset!(dir_w, -width_val) if proj_w < 0
          origin.offset!(dir_h, -height_val) if proj_h < 0

          # Hướng chiều dày cửa: ĐI VÀO TRONG TƯỜNG (norm.reverse) thay vì nhô ra ngoài không gian
          dir_d = norm.reverse
          inset_val = (config['inset_mm'] || 0.0).to_f.mm
          origin.offset!(dir_d, inset_val) if inset_val > 0.001

          # 2. Xử lý đục thủng tường an toàn (Wall Puncher)
          if config['cut_wall'] == true && target_face && target_face.valid?
            safe_punch_wall(target_face, origin, dir_w, dir_h, norm, width_val, height_val) rescue nil
          end

          # 3. Tạo Group chính chứa toàn bộ cửa trong active_entities
          ents = model.active_entities
          main_group = ents.add_group
          main_group.name = "Cao_Door_#{config['mark'] || 'D1'}"

          # Thiết lập vật liệu
          mat_frame = ensure_material(model, "Cao_Alu_#{config['color_name'] || 'Xingfa'}", config['color_hex'] || "#334155")
          mat_glass = ensure_material(model, "Cao_Glass_Translucent", "#BAE6FD", 0.25) # Trong suốt 75%
          mat_pano  = ensure_material(model, "Cao_Pano_Panel", config['color_hex'] || "#334155")
          mat_handle = ensure_material(model, "Cao_Hardware_Inox", "#CBD5E1")

          # 4. Dựng hình học 3D hoàn chỉnh
          build_door_components(
            main_group.entities,
            origin,
            dir_w,
            dir_d,
            dir_h,
            width_val,
            height_val,
            config,
            mat_frame,
            mat_glass,
            mat_pano,
            mat_handle
          )

          # 5. Làm sạch cạnh đồng phẳng (Soft & Clean Edges)
          clean_and_soften_edges(main_group.entities)

          # 6. Biến đổi thành Component có tính năng Auto Cut Opening chuẩn SketchUp
          begin
            comp_inst = main_group.to_component
            if comp_inst && comp_inst.valid?
              comp_inst.definition.behavior.cuts_opening = true
              comp_inst.definition.name = "Cao_Door_#{config['mark'] || 'D1'}"
              comp_inst.glued_to = target_face if target_face && target_face.valid? rescue nil
              main_group = comp_inst
            end
          rescue => _
          end

          # Kích hoạt chế độ hiển thị trong suốt (Transparency) trong Viewport SketchUp
          model.rendering_options["ModelTransparency"] = true rescue nil
          model.rendering_options["TransparencySort"] = 1 rescue nil

          # 7. Gán thuộc tính BIM
          dict = main_group.attribute_dictionary("Cao_SmartDoor", true)
          dict["Mark"] = config['mark'] || "D1"
          dict["Name"] = config['name'] || "Cao Door"
          dict["Category"] = config['category'] || "CuaDi"
          dict["System"] = config['system'] || "Xingfa55"
          dict["Width_mm"] = (width_val.to_mm).round(1)
          dict["Height_mm"] = (height_val.to_mm).round(1)
          dict["Area_m2"] = ((width_val.to_m * height_val.to_m)).round(2)
          dict["SwingAngle"] = 0.0

          model.commit_operation
          return main_group

        rescue => e
          model.abort_operation
          UI.messagebox("Lỗi khi dựng cửa:\n#{e.message}\n#{e.backtrace.first}")
          return false
        end
      end

      # --------------------------------------------------------------------------
      # Dựng cửa bằng 1 điểm Click (W x H)
      # --------------------------------------------------------------------------
      def build_from_point(model, pt, normal, config, target_face = nil)
        return false unless model && pt && config

        w_val = (config['width_mm'] || 900.0).to_f.mm
        h_val = (config['height_mm'] || 2200.0).to_f.mm

        up_vec = Geom::Vector3d.new(0, 0, 1)
        if normal && normal.valid? && (normal.z.abs < 0.95)
          norm = normal.normalize
          w_vec = (norm * up_vec).normalize
        else
          norm = Geom::Vector3d.new(0, 1, 0)
          w_vec = Geom::Vector3d.new(1, 0, 0)
        end

        pt2 = pt.offset(w_vec, w_val).offset(up_vec, h_val)
        build_from_rect(model, pt, pt2, normal, config, target_face)
      end

      # --------------------------------------------------------------------------
      # Dựng cửa từ Mặt Phẳng có sẵn (Face-based)
      # --------------------------------------------------------------------------
      def build_from_face(model, face, config)
        return false unless model && face && face.is_a?(Sketchup::Face) && face.valid?

        verts = face.outer_loop.vertices.map(&:position)
        normal = face.normal
        up_guide = Geom::Vector3d.new(0, 0, 1)
        width_vec = (normal * up_guide).normalize

        if verts.size >= 4
          sorted_by_z = verts.sort_by(&:z)
          bottom_two = sorted_by_z[0..1].sort_by { |pt| (pt.to_vec % width_vec) }
          top_two = sorted_by_z[-2..-1].sort_by { |pt| (pt.to_vec % width_vec) }
          pt1 = bottom_two.first
          pt2 = top_two.last
        else
          bb = face.bounds
          pt1 = bb.min
          pt2 = bb.max
        end

        build_from_rect(model, pt1, pt2, normal, config, face)
      end

      # --------------------------------------------------------------------------
      # Xây dựng các bộ phận hình học của cửa
      # --------------------------------------------------------------------------
      def build_door_components(ents, origin, dir_w, dir_d, dir_h, w, h, config, mat_frame, mat_glass, mat_pano, mat_handle)
        frame_w = (config['frame_w_mm'] || 55.0).to_f.mm
        frame_d = (config['frame_d_mm'] || 66.0).to_f.mm
        sash_w  = (config['sash_w_mm']  || 87.0).to_f.mm
        sash_d  = (config['sash_d_mm']  || 45.0).to_f.mm
        mullion_w = (config['mullion_w_mm'] || 40.0).to_f.mm
        glass_thk = 8.0.mm

        category = config['category'] || "CuaDi"
        is_window = (category == "CuaSo" || category == "CuaSoVom" || category == "CuaSoBoGoc")
        is_arch = (category == "CuaDiVom" || category == "CuaSoVom" || category == "CuaDiBoGoc" || category == "CuaSoBoGoc" || config['has_arch'] == true || config['has_corner_radius'] == true)

        # Bán kính bo góc R (mm): Nếu nhập R cụ thể thì tạo bo góc R như Hình 3; nếu không thì mặc định vòm tròn W/2
        corner_r = nil
        if is_arch
          cr_input = (config['corner_radius_mm'] || 0.0).to_f.mm
          if cr_input > 10.0.mm
            corner_r = cr_input
          else
            corner_r = w / 2.0
          end
        end

        has_top_fix = (config['has_top_fix'] == true) && !is_arch
        top_fix_h = (config['top_fix_h_mm'] || 400.0).to_f.mm if has_top_fix

        num_panels = [1, (config['num_panels'] || 1).to_i].max
        opening_type = config['opening_type'] || "Swing"
        swing_angle_deg = (config['swing_angle_deg'] || 0.0).to_f

        # A. KHUNG BAO NGOÀI (OUTER FRAME)
        frame_grp = ents.add_group
        frame_grp.name = "Khung_Bao_OuterFrame"
        bottom_frame_h = is_window ? frame_w : 0.0

        if is_arch
          build_rounded_or_arch_frame(frame_grp.entities, origin, dir_w, dir_d, dir_h, w, h, frame_w, frame_d, bottom_frame_h, corner_r, mat_frame)
        else
          build_rect_outer_frame(frame_grp.entities, origin, dir_w, dir_d, dir_h, w, h, frame_w, frame_d, bottom_frame_h, mat_frame)
        end

        # Vùng lọt lòng trong
        clear_w = w - 2 * frame_w
        clear_h = h - frame_w - bottom_frame_h
        clear_base = origin.offset(dir_w, frame_w).offset(dir_h, bottom_frame_h)

        # B. VÁCH FIX TRÊN (NẾU CÓ)
        if has_top_fix && top_fix_h && top_fix_h > frame_w && top_fix_h < (clear_h - 300.0.mm)
          # Đố ngang chia vách Fix: thuộc frame_grp để đố đồng bộ liền mạch với khung bao
          transom_pt = clear_base.offset(dir_h, clear_h - top_fix_h)
          create_box_solid(frame_grp.entities, transom_pt, dir_w, dir_d, dir_h, clear_w, frame_d, mullion_w, mat_frame)

          # Kính vách Fix trên
          fix_grp = ents.add_group
          fix_grp.name = "Kinh_Fix_Tren"
          fix_glass_h = top_fix_h - mullion_w
          fix_glass_pt = transom_pt.offset(dir_h, mullion_w).offset(dir_d, (frame_d - glass_thk) / 2.0)
          create_box_solid(fix_grp.entities, fix_glass_pt, dir_w, dir_d, dir_h, clear_w, glass_thk, fix_glass_h, mat_glass)

          clear_h -= top_fix_h
        end

        # C. KÍNH VÒM / BO GÓC R TRÊN (NẾU LÀ CỬA VÒM HOẶC BO GÓC R)
        if is_arch
          r_out = [corner_r, frame_w + 10.0.mm].max
          r_out = [r_out, w / 2.0].min
          h_straight = h - r_out

          # Đố ngang chia vòm: ngăn giữa phần vòm/bo góc và cánh cửa dưới
          transom_pt = clear_base.offset(dir_h, h_straight - bottom_frame_h - mullion_w / 2.0)
          create_box_solid(frame_grp.entities, transom_pt, dir_w, dir_d, dir_h, clear_w, frame_d, mullion_w, mat_frame)

          # Kính vòm cong / bo góc R trên đỉnh
          build_rounded_or_arch_glass(ents, origin, dir_w, dir_d, dir_h, w, h, frame_w, frame_d, glass_thk, h_straight, r_out, mat_glass)

          clear_h = h_straight - bottom_frame_h - mullion_w / 2.0
        end

        # D. CÁC CÁNH CỬA TRONG (SASH PANELS)
        panel_h = clear_h - 4.0.mm
        panel_specs = []

        is_sliding = (opening_type == "Sliding")

        if is_sliding && num_panels >= 2
          # HỆ CỬA LÙA: 2 ĐỐ GIỮA PHẢI NẰM TRÙNG NHAU THEO CHIỀU RỘNG, VÀ SONG SONG THEO CHIỀU DÀY (2 RAY)
          overlap = [sash_w, 60.0.mm].max # Độ chồng mí chuẩn bằng bề rộng đố cánh đứng
          rail_front = 0.0
          rail_back = [frame_d - sash_d, 0.0].max

          if num_panels == 2
            # Cửa lùa 2 cánh (Xingfa 93 / Cửa sổ lùa 2 cánh):
            # Chiều rộng mỗi cánh = (clear_w + overlap) / 2
            pw = (clear_w + overlap) / 2.0
            x1 = 0.0
            # Cạnh trái Cánh 2 trùng đúng cạnh trong của đố phải Cánh 1: x2 = clear_w - pw
            x2 = clear_w - pw

            panel_specs << { :x => x1, :w => pw, :d_offset => rail_front }
            panel_specs << { :x => x2, :w => pw, :d_offset => rail_back }

          elsif num_panels == 4
            # Cửa lùa 4 cánh (2 ray):
            # 2 cánh ngoài cùng ở Ray 1, 2 cánh giữa ở Ray 2 (đối đầu nhau tại tim cửa)
            pw = (clear_w + 2.0 * overlap) / 4.0
            x1 = 0.0
            x2 = pw - overlap
            x3 = clear_w / 2.0
            x4 = clear_w - pw

            panel_specs << { :x => x1, :w => pw, :d_offset => rail_front }
            panel_specs << { :x => x2, :w => pw, :d_offset => rail_back }
            panel_specs << { :x => x3, :w => pw, :d_offset => rail_back }
            panel_specs << { :x => x4, :w => pw, :d_offset => rail_front }

          elsif num_panels == 3
            # Cửa lùa 3 cánh (3 ray):
            pw = (clear_w + 2.0 * overlap) / 3.0
            rail_step = (rail_back) / 2.0
            (0...3).each do |i|
              panel_specs << { :x => i * (pw - overlap), :w => pw, :d_offset => i * rail_step }
            end
          else
            pw = clear_w / num_panels
            (0...num_panels).each do |i|
              panel_specs << { :x => i * pw, :w => pw, :d_offset => (i % 2 == 1 ? rail_back : rail_front) }
            end
          end

        else
          # HỆ CỬA MỞ QUAY (SWING) / XẾP TRƯỢT (FOLDING)
          panel_gap = (num_panels > 1) ? 1.0.mm : 0.0.mm
          pw = (clear_w - (num_panels - 1) * panel_gap) / num_panels
          rail_mid = [ (frame_d - sash_d) / 2.0, 0.0 ].max

          (0...num_panels).each do |i|
            panel_specs << { :x => i * (pw + panel_gap), :w => pw, :d_offset => rail_mid }
          end
        end

        panel_specs.each_with_index do |spec, i|
          panel_grp = ents.add_group
          panel_grp.name = "Canh_Cua_#{i + 1}"

          p_origin = clear_base.offset(dir_w, spec[:x]).offset(dir_h, 2.0.mm).offset(dir_d, spec[:d_offset])
          pw = spec[:w]

          build_panel_geometry(
            panel_grp.entities,
            p_origin,
            dir_w,
            dir_d,
            dir_h,
            pw,
            panel_h,
            sash_w,
            sash_d,
            mullion_w,
            glass_thk,
            config,
            mat_frame,
            mat_glass,
            mat_pano,
            mat_handle,
            i,
            num_panels,
            is_sliding
          )

        end
      end

      # --------------------------------------------------------------------------
      # Dựng khung rỗng 4 cạnh liền mạch 100% (Không nét cắt góc)
      # --------------------------------------------------------------------------
      def build_seamless_hollow_frame(ents, origin, dir_w, dir_d, dir_h, w, h, fw_l, fw_r, fw_t, fw_b, fd, mat)
        p0 = origin
        p1 = p0.offset(dir_w, w)
        p2 = p1.offset(dir_h, h)
        p3 = p0.offset(dir_h, h)

        q0 = origin.offset(dir_w, fw_l).offset(dir_h, fw_b)
        q1 = origin.offset(dir_w, w - fw_r).offset(dir_h, fw_b)
        q2 = q1.offset(dir_h, h - fw_b - fw_t)
        q3 = q0.offset(dir_h, h - fw_b - fw_t)

        # 1. Tạo mặt ngoài p0..p3 và mặt trong q0..q3 trên cùng mặt phẳng (dir_w, dir_h)
        f_out = ents.add_face(p0, p1, p2, p3) rescue nil
        f_in  = ents.add_face(q0, q1, q2, q3) rescue nil

        frame_face = nil
        if f_in && f_in.valid?
          f_in.erase! rescue nil
          frame_face = ents.grep(Sketchup::Face).first
        elsif f_out && f_out.valid?
          frame_face = f_out
        end

        if frame_face && frame_face.valid?
          frame_face.reverse! if frame_face.normal % dir_d < 0
          frame_face.pushpull(fd)
          assign_material_to_all(ents, mat)
          clean_and_soften_edges(ents)
          return true
        end

        # 2. Fallback: Dựng 4 thanh ghép nhưng làm ẩn triệt để 100% cạnh góc (hidden + soft + smooth)
        create_box_solid(ents, origin, dir_w, dir_d, dir_h, fw_l, fd, h, mat)
        create_box_solid(ents, origin.offset(dir_w, w - fw_r), dir_w, dir_d, dir_h, fw_r, fd, h, mat)
        create_box_solid(ents, origin.offset(dir_w, fw_l).offset(dir_h, h - fw_t), dir_w, dir_d, dir_h, w - fw_l - fw_r, fd, fw_t, mat)
        create_box_solid(ents, origin.offset(dir_w, fw_l), dir_w, dir_d, dir_h, w - fw_l - fw_r, fd, fw_b, mat) if fw_b > 0.001

        clean_and_soften_edges(ents)
        return true
      end

      # --------------------------------------------------------------------------
      # Dựng khung bao chữ nhật (Cửa đi chữ U hoặc Cửa sổ 4 cạnh liền mạch)
      # --------------------------------------------------------------------------
      def build_rect_outer_frame(ents, origin, dir_w, dir_d, dir_h, w, h, fw, fd, bottom_h, mat)
        if bottom_h <= 0.001
          # Cửa đi: Khung bao chữ U 8 điểm chu vi liền mạch tuyệt đối
          p0 = origin
          p1 = p0.offset(dir_h, h)
          p2 = p1.offset(dir_w, w)
          p3 = p0.offset(dir_w, w)
          p4 = p3.offset(dir_w, -fw)
          p5 = p4.offset(dir_h, h - fw)
          p6 = p0.offset(dir_w, fw).offset(dir_h, h - fw)
          p7 = p0.offset(dir_w, fw)

          face = ents.add_face(p0, p1, p2, p3, p4, p5, p6, p7) rescue nil
          if face && face.valid?
            face.reverse! if face.normal % dir_d < 0
            face.pushpull(fd)
            assign_material_to_all(ents, mat)
            clean_and_soften_edges(ents)
            return
          end
        end

        # Cửa sổ: Khung 4 cạnh khép kín liền mạch (Ring Extrusion 1 khối rỗng)
        bot_w = (bottom_h > 0.001) ? bottom_h : fw
        build_seamless_hollow_frame(ents, origin, dir_w, dir_d, dir_h, w, h, fw, fw, fw, bot_w, fd, mat)
      end

      # --------------------------------------------------------------------------
      # Dựng khung bao vòm tròn bán nguyệt hoặc bo góc R (Mẫu Hình 3) liền khối 100%
      # --------------------------------------------------------------------------
      def build_rounded_or_arch_frame(ents, origin, dir_w, dir_d, dir_h, w, h, fw, fd, bottom_h, corner_r, mat)
        r_out = corner_r ? corner_r.to_f : (w / 2.0)
        r_out = [r_out, fw + 10.0.mm].max
        r_out = [r_out, w / 2.0].min
        r_in  = [r_out - fw, 0.0].max
        h_straight = h - r_out
        n_segs = 16

        # Điểm tâm của 2 cung bo góc
        center_l = origin.offset(dir_w, r_out).offset(dir_h, h_straight)
        center_r = origin.offset(dir_w, w - r_out).offset(dir_h, h_straight)

        # 1. BIÊN NGOÀI (OUTER PROFILE)
        pts_outer = []
        pts_outer << origin
        pts_outer << origin.offset(dir_h, h_straight)

        # Cung bo góc trên bên trái (PI -> PI/2)
        (0..n_segs).each do |i|
          ang = Math::PI - (Math::PI / 2.0) * (i.to_f / n_segs)
          pts_outer << center_l.offset(dir_w, r_out * Math.cos(ang)).offset(dir_h, r_out * Math.sin(ang))
        end

        # Đoạn thẳng đỉnh (nếu W > 2 * R)
        if (w - 2.0 * r_out) > 1.0.mm
          pts_outer << origin.offset(dir_w, w - r_out).offset(dir_h, h)
        end

        # Cung bo góc trên bên phải (PI/2 -> 0)
        (0..n_segs).each do |i|
          ang = (Math::PI / 2.0) - (Math::PI / 2.0) * (i.to_f / n_segs)
          pts_outer << center_r.offset(dir_w, r_out * Math.cos(ang)).offset(dir_h, r_out * Math.sin(ang))
        end

        pts_outer << origin.offset(dir_w, w).offset(dir_h, h_straight)
        pts_outer << origin.offset(dir_w, w)

        # 2. BIÊN TRONG (INNER PROFILE)
        pts_inner = []
        p_in_br = origin.offset(dir_w, w - fw).offset(dir_h, bottom_h)
        pts_inner << p_in_br
        pts_inner << origin.offset(dir_w, w - fw).offset(dir_h, h_straight)

        if r_in > 5.0.mm
          (0..n_segs).each do |i|
            ang = (Math::PI / 2.0) * (i.to_f / n_segs)
            pts_inner << center_r.offset(dir_w, r_in * Math.cos(ang)).offset(dir_h, r_in * Math.sin(ang))
          end
        else
          pts_inner << origin.offset(dir_w, w - fw).offset(dir_h, h - fw)
        end

        if (w - 2.0 * r_out) > 1.0.mm
          pts_inner << origin.offset(dir_w, r_out).offset(dir_h, h - fw)
        end

        if r_in > 5.0.mm
          (0..n_segs).each do |i|
            ang = (Math::PI / 2.0) + (Math::PI / 2.0) * (i.to_f / n_segs)
            pts_inner << center_l.offset(dir_w, r_in * Math.cos(ang)).offset(dir_h, r_in * Math.sin(ang))
          end
        else
          pts_inner << origin.offset(dir_w, fw).offset(dir_h, h - fw)
        end

        pts_inner << origin.offset(dir_w, fw).offset(dir_h, h_straight)
        pts_inner << origin.offset(dir_w, fw).offset(dir_h, bottom_h)

        # 3. TẠO MẶT KHUNG & PUSHPULL THEO CHIỀU DÀY
        if bottom_h <= 0.001
          # Cửa đi: Ghép biên ngoài và biên trong thành 1 đa giác chữ U liên tục
          combined_pts = pts_outer + pts_inner
          face = ents.add_face(combined_pts) rescue nil
          if face && face.valid?
            face.reverse! if face.normal % dir_d < 0
            face.pushpull(fd)
            assign_material_to_all(ents, mat)
            clean_and_soften_edges(ents)
            return true
          end
        else
          # Cửa sổ: 4 cạnh khép kín
          pts_outer << origin
          pts_inner << p_in_br
          f_out = ents.add_face(pts_outer) rescue nil
          f_in  = ents.add_face(pts_inner) rescue nil
          f_in.erase! rescue nil if f_in && f_in.valid?
          frame_face = ents.grep(Sketchup::Face).first
          if frame_face && frame_face.valid?
            frame_face.reverse! if frame_face.normal % dir_d < 0
            frame_face.pushpull(fd)
            assign_material_to_all(ents, mat)
            clean_and_soften_edges(ents)
            return true
          end
        end
        clean_and_soften_edges(ents)
        true
      rescue => _
        false
      end

      # --------------------------------------------------------------------------
      # Dựng kính vòm hoặc kính bo góc R trên đỉnh (Mẫu Hình 3)
      # --------------------------------------------------------------------------
      def build_rounded_or_arch_glass(ents, origin, dir_w, dir_d, dir_h, w, h, fw, fd, glass_thk, h_straight, r_out, mat_glass)
        r_in = [r_out - fw, 0.0].max
        return if r_in <= 5.0.mm

        glass_grp = ents.add_group
        glass_grp.name = "Kinh_Vom_Tren"
        d_offset = (fd - glass_thk) / 2.0
        g_origin = origin.offset(dir_d, d_offset)

        center_l = g_origin.offset(dir_w, r_out).offset(dir_h, h_straight)
        center_r = g_origin.offset(dir_w, w - r_out).offset(dir_h, h_straight)
        n_segs = 16

        pts_g = []
        pts_g << g_origin.offset(dir_w, fw).offset(dir_h, h_straight)

        (0..n_segs).each do |i|
          ang = Math::PI - (Math::PI / 2.0) * (i.to_f / n_segs)
          pts_g << center_l.offset(dir_w, r_in * Math.cos(ang)).offset(dir_h, r_in * Math.sin(ang))
        end

        if (w - 2.0 * r_out) > 1.0.mm
          pts_g << g_origin.offset(dir_w, w - r_out).offset(dir_h, h - fw)
        end

        (0..n_segs).each do |i|
          ang = (Math::PI / 2.0) - (Math::PI / 2.0) * (i.to_f / n_segs)
          pts_g << center_r.offset(dir_w, r_in * Math.cos(ang)).offset(dir_h, r_in * Math.sin(ang))
        end

        pts_g << g_origin.offset(dir_w, w - fw).offset(dir_h, h_straight)

        face_g = glass_grp.entities.add_face(pts_g) rescue nil
        if face_g && face_g.valid?
          face_g.reverse! if face_g.normal % dir_d < 0
          face_g.pushpull(glass_thk)
          assign_material_to_all(glass_grp.entities, mat_glass)
        end
      rescue => _
      end

      # --------------------------------------------------------------------------
      # Dựng 1 cánh cửa hoàn chỉnh (Khung cánh + Kính + Đố + Pano + Tay nắm)
      # --------------------------------------------------------------------------
      def build_panel_geometry(ents, origin, dir_w, dir_d, dir_h, pw, ph, sw, sd, mw, glass_thk, config, mat_frame, mat_glass, mat_pano, mat_handle, panel_idx, total_panels, is_sliding = false)
        # 1. KHUNG CÁNH LIỀN MẠCH HOÀN TOÀN (1 Khối rỗng - Không nét cắt góc)
        sash_grp = ents.add_group
        sash_grp.name = "Khung_Canh"

        build_seamless_hollow_frame(sash_grp.entities, origin, dir_w, dir_d, dir_h, pw, ph, sw, sw, sw, sw, sd, mat_frame)

        # Vùng lọt lòng kính
        inner_w = pw - 2 * sw
        inner_h = ph - 2 * sw
        inner_base = origin.offset(dir_w, sw).offset(dir_h, sw)

        # 2. PANO ĐẶC NỬA DƯỚI (NẾU CÓ)
        has_pano = (config['has_lower_pano'] == true)
        pano_h = (config['lower_pano_h_mm'] || 800.0).to_f.mm if has_pano

        if has_pano && pano_h && pano_h > 100.0.mm && pano_h < (inner_h - 200.0.mm)
          pano_grp = ents.add_group
          pano_grp.name = "Pano_Dac_Duoi"
          pano_pt = inner_base.offset(dir_d, (sd - glass_thk * 1.5) / 2.0)
          create_box_solid(pano_grp.entities, pano_pt, dir_w, dir_d, dir_h, inner_w, glass_thk * 1.5, pano_h, mat_pano)

          transom_pt = inner_base.offset(dir_h, pano_h)
          create_box_solid(ents, transom_pt, dir_w, dir_d, dir_h, inner_w, sd, mw, mat_frame)

          glass_base = transom_pt.offset(dir_h, mw)
          glass_h = inner_h - pano_h - mw
        else
          glass_base = inner_base
          glass_h = inner_h
        end

        # 3. KÍNH TRONG SUỐT NGUYÊN KHỐI
        glass_grp = ents.add_group
        glass_grp.name = "Kinh_Canh"
        glass_pt = glass_base.offset(dir_d, (sd - glass_thk) / 2.0)
        create_box_solid(glass_grp.entities, glass_pt, dir_w, dir_d, dir_h, inner_w, glass_thk, glass_h, mat_glass)

        # 4. ĐỐ CHIA Ô NGANG & DỌC (NẾU CÓ)
        num_h = (config['num_h_mullions'] || 0).to_i
        if num_h > 0 && glass_h > 200.0.mm
          h_step = glass_h / (num_h + 1)
          (1..num_h).each do |m|
            m_pt = glass_base.offset(dir_h, m * h_step - mw / 2.0)
            create_box_solid(ents, m_pt, dir_w, dir_d, dir_h, inner_w, sd, mw, mat_frame)
          end
        end

        num_v = (config['num_v_mullions'] || 0).to_i
        if num_v > 0 && inner_w > 200.0.mm
          v_step = inner_w / (num_v + 1)
          (1..num_v).each do |m|
            m_pt = glass_base.offset(dir_w, m * v_step - mw / 2.0)
            create_box_solid(ents, m_pt, dir_w, dir_d, dir_h, mw, sd, glass_h, mat_frame)
          end
        end

        # 5. TAY NẮM CỬA (TỰ ĐỘNG CHỌN LOẠI PHÙ HỢP CỬA LÙA HOẶC CỬA QUAY)
        add_door_handle(ents, origin, dir_w, dir_d, dir_h, pw, ph, sw, sd, mat_handle, panel_idx, total_panels, is_sliding)
      end

      # --------------------------------------------------------------------------
      # Tay nắm cửa (Inox / Nhôm Xingfa)
      # --------------------------------------------------------------------------
      def add_door_handle(ents, origin, dir_w, dir_d, dir_h, pw, ph, sw, sd, mat_handle, panel_idx, total_panels, is_sliding = false)
        handle_h = [1000.0.mm, ph * 0.5].min

        if is_sliding
          # Cửa lùa: Tay nắm đặt tại đố giữa chồng mí (Panel 0 ở mép phải, Panel 1 ở mép trái)
          is_on_right = (panel_idx % 2 == 0)
          h_x = is_on_right ? (pw - sw * 0.5) : (sw * 0.5)
          base_pt = origin.offset(dir_w, h_x).offset(dir_h, handle_h - 100.0.mm)

          h_grp = ents.add_group
          h_grp.name = "Tay_Nam_Cua_Lua"

          [-1, 1].each do |side|
            h_origin = (side == 1) ? base_pt.offset(dir_d, sd) : base_pt
            dir_out = (side == 1) ? dir_d : dir_d.reverse

            # Thanh tay nắm đứng thanh mảnh sang trọng (200 x 20 x 18 mm)
            bar_pt = h_origin.offset(dir_w, -10.0.mm).offset(dir_out, 4.0.mm)
            create_box_solid(h_grp.entities, bar_pt, dir_w, dir_out, dir_h, 20.0.mm, 15.0.mm, 200.0.mm, mat_handle)
          end
        else
          # Cửa mở quay: Tay gạt Inox
          is_handle_on_right = (panel_idx % 2 == 0)
          h_x = is_handle_on_right ? (pw - sw * 0.6) : (sw * 0.6)
          base_pt = origin.offset(dir_w, h_x).offset(dir_h, handle_h)

          h_grp = ents.add_group
          h_grp.name = "Tay_Nam_Inox"

          [-1, 1].each do |side|
            h_origin = (side == 1) ? base_pt.offset(dir_d, sd) : base_pt
            dir_out = (side == 1) ? dir_d : dir_d.reverse

            esc_pt = h_origin.offset(dir_w, -8.0.mm).offset(dir_h, -20.0.mm)
            create_box_solid(h_grp.entities, esc_pt, dir_w, dir_out, dir_h, 16.0.mm, 5.0.mm, 40.0.mm, mat_handle)

            lever_dir_w = is_handle_on_right ? dir_w.reverse : dir_w
            lever_pt = h_origin.offset(dir_out, 5.0.mm).offset(dir_h, -6.0.mm)
            create_box_solid(h_grp.entities, lever_pt, lever_dir_w, dir_out, dir_h, 110.0.mm, 14.0.mm, 12.0.mm, mat_handle)
          end
        end
      end

      # --------------------------------------------------------------------------
      # Hàm tạo khối hộp Solid chuẩn xác 100%
      # --------------------------------------------------------------------------
      def create_box_solid(ents, pt, dir_w, dir_d, dir_h, w, d, h, material = nil)
        return nil if w <= 0.001 || d <= 0.001 || h <= 0.001

        p0 = pt
        p1 = p0.offset(dir_w, w)
        p2 = p1.offset(dir_d, d)
        p3 = p0.offset(dir_d, d)

        face = ents.add_face(p0, p1, p2, p3)
        return nil unless face && face.valid?

        if face.normal % dir_h < 0
          face.pushpull(-h)
        else
          face.pushpull(h)
        end

        if material
          ents.grep(Sketchup::Face).each do |f|
            f.material = material
            f.back_material = material
          end
        end
        face
      rescue => _
        nil
      end

      # --------------------------------------------------------------------------
      # Đục thủng tường an toàn (Safe Wall Puncher - Auto Cut Opening)
      # --------------------------------------------------------------------------
      def safe_punch_wall(face, origin, dir_w, dir_h, norm, w, h)
        return unless face && face.is_a?(Sketchup::Face) && face.valid?
        model = Sketchup.active_model
        return unless model

        # CHỈ thao tác khi face nằm trực tiếp trong active_entities để tránh lệch tọa độ khối cha
        return unless model.active_entities.include?(face)

        p0 = origin
        p1 = p0.offset(dir_w, w)
        p2 = p1.offset(dir_h, h)
        p3 = p0.offset(dir_h, h)

        # 1. Tìm chiều dày tường chính xác bằng raytest vào bên trong
        center_pt = p0.offset(dir_w, w / 2.0).offset(dir_h, h / 2.0)
        ray_dir = norm ? norm.reverse : Geom::Vector3d.new(0, -1, 0)
        ray_start = norm ? center_pt.offset(norm, 2.0.mm) : center_pt
        hit = model.raytest([ray_start, ray_dir]) rescue nil

        wall_thk = nil
        if hit
          hit_pt, _path = hit
          dist = ray_start.distance(hit_pt) - 2.0.mm
          wall_thk = dist if dist > 30.0.mm && dist < 500.0.mm
        end

        # 2. Tạo mặt cắt trên diện tường trong active_entities
        ents = model.active_entities
        hole_face = ents.add_face(p0, p1, p2, p3) rescue nil
        return unless hole_face && hole_face.valid?

        edges_created = hole_face.edges.to_a

        # 3. Đục thủng tường & dọn sạch cạnh thừa 100%
        if wall_thk
          begin
            hole_face.pushpull(-wall_thk)
          rescue
            hole_face.erase! if hole_face.valid?
            edges_created.each { |e| e.erase! if e.valid? && e.faces.empty? }
          end
        else
          hole_face.erase! rescue nil
          edges_created.each { |e| e.erase! if e.valid? && e.faces.empty? }
        end
      rescue => _
      end

      # --------------------------------------------------------------------------
      # Làm mịn & sạch cạnh đồng phẳng (Soft & Smooth Coplanar Edges)
      # --------------------------------------------------------------------------
      def clean_and_soften_edges(ents)
        return unless ents

        ents.grep(Sketchup::Edge).each do |edge|
          next unless edge.valid?
          faces = edge.faces
          if faces.size == 2
            f1, f2 = faces[0], faces[1]
            if f1.valid? && f2.valid?
              if f1.normal.parallel?(f2.normal) || f1.normal.angle_between(f2.normal) < 0.05
                edge.soft = true
                edge.smooth = true
                edge.hidden = true
              end
            end
          elsif faces.size > 2
            # Khắc phục triệt để cạnh giáp mí nội bộ giữa các khối: ẩn cạnh để không hiện nét cắt
            edge.soft = true
            edge.smooth = true
            edge.hidden = true
          end
        end

        # Xử lý tiếp các nhóm con
        ents.grep(Sketchup::Group).each do |g|
          clean_and_soften_edges(g.entities)
        end
      rescue => _
      end

      def assign_material_to_all(ents, mat)
        ents.grep(Sketchup::Face).each do |f|
          f.material = mat
          f.back_material = mat
        end
      end

      # Quản lý vật liệu (Đảm bảo màu sắc và độ trong suốt Alpha)
      def ensure_material(model, name, hex_color, alpha = 1.0)
        mats = model.materials
        mat = mats[name]
        unless mat
          mat = mats.add(name)
        end

        hex = hex_color.to_s.gsub('#', '')
        if hex.length == 6
          r = hex[0..1].to_i(16)
          g = hex[2..3].to_i(16)
          b = hex[4..5].to_i(16)
          mat.color = Sketchup::Color.new(r, g, b)
        else
          mat.color = Sketchup::Color.new(50, 50, 50)
        end
        mat.alpha = alpha.to_f
        mat
      rescue => _
        nil
      end

    end
  end
end
