# ==============================================================================
# CAO DOOR & WINDOW - HTMLDIALOG CONTROLLER
# Quản lý giao diện HTML5/CSS3 chuẩn Revit WPF & NamO Door
# KHẮC PHỤC TRIỆT ĐỂ:
# 1. UI KHÔNG BỊ ẨN XUỐNG DƯỚI (Dùng STYLE_WINDOW để luôn Floating On Top)
# 2. XỬ LÝ AN TOÀN JSON TRUYỀN TỪ JS (Chống lỗi Type conversion)
# 3. TỰ ĐỘNG THU GỌN KHI VẼ & KHÔI PHỤC KÍCH THƯỚC LINH HOẠT
# ==============================================================================

require 'sketchup.rb'
require 'json'

module CaoStructural
  module SmartDoor
    module Dialog
      extend self

      @dialog = nil
      @current_config = nil
      @tool = nil

      # Kích thước chuẩn
      FULL_WIDTH   = 1180
      FULL_HEIGHT  = 780
      MINI_WIDTH   = 420
      MINI_HEIGHT  = 540

      def show_dialog
        if @dialog && @dialog.visible?
          @dialog.bring_to_front
          return
        end

        html_path = File.join(__dir__, 'ui', 'index.html')
        unless File.exist?(html_path)
          UI.messagebox("Không tìm thấy file giao diện:\n#{html_path}")
          return
        end

        # QUAN TRỌNG: STYLE_WINDOW giúp dialog LUÔN LUÔN NỔI TRÊN VIEWPORT SKETCHUP
        # Không bao giờ bị cửa sổ SketchUp đè lên hay ẩn xuống dưới khi bấm vẽ!
        options = {
          :dialog_title    => "Cao Door & Window - Hệ Cửa Thông Minh Xingfa & Gỗ",
          :preferences_key => "CaoStructural_SmartDoor_Dialog_v3",
          :scrollable      => false,
          :resizable       => true,
          :width           => FULL_WIDTH,
          :height          => FULL_HEIGHT,
          :min_width       => 380,
          :min_height      => 460,
          :style           => UI::HtmlDialog::STYLE_WINDOW
        }

        @dialog = UI::HtmlDialog.new(options)
        @dialog.set_file(html_path)

        register_callbacks(@dialog)
        @dialog.show
      end

      def register_callbacks(dialog)
        # Helper parse config an toàn (hỗ trợ cả String JSON lẫn Hash tự parse)
        parse_cfg = lambda do |raw|
          if raw.is_a?(Hash)
            raw
          elsif raw.is_a?(String)
            JSON.parse(raw)
          else
            {}
          end
        end

        # 0. Vẽ trực tiếp tức thì vào mô hình (Instant 1-Click Generation)
        dialog.add_action_callback("draw_immediate") do |_action_context, config_param|
          begin
            config = parse_cfg.call(config_param)
            @current_config = config
            model = Sketchup.active_model
            unless model
              UI.messagebox("Vui lòng mở một file SketchUp trước khi tạo cửa!")
              next
            end

            sel = model.selection
            faces = sel ? sel.grep(Sketchup::Face) : []
            if faces.any?
              created = DoorBuilder.build_from_face(model, faces.first, config)
              if created
                UI.messagebox("✅ Đã tạo cửa '#{config['mark'] || 'D1'}' tự động khớp theo mặt phẳng đang chọn!")
              end
            else
              # Đặt tại điểm gốc [0, 0, 0] hoặc theo hướng nhìn
              pt = Geom::Point3d.new(0, 0, 0)
              norm = Geom::Vector3d.new(0, 1, 0)
              created = DoorBuilder.build_from_point(model, pt, norm, config, nil)
              if created
                UI.messagebox("✅ Đã dựng cửa 3D '#{config['mark'] || 'D1'}' (#{config['width_mm']} × #{config['height_mm']} mm) thành công tại tọa độ gốc [0,0,0]!\n\n💡 Bạn có thể dùng công cụ Move (M) để di chuyển cửa đến vị trí mong muốn.")
              end
            end
            @dialog.bring_to_front if @dialog
          rescue => e
            UI.messagebox("Lỗi khi tạo cửa trực tiếp:\n#{e.message}\n#{e.backtrace.first}")
          end
        end

        # 1. Quét vùng 2 điểm (Rectangle Pick Tool)
        dialog.add_action_callback("start_draw") do |_action_context, config_param|
          begin
            config = parse_cfg.call(config_param)
            @current_config = config
            
            # Thu gọn nhẹ kích thước dialog để người dùng nhìn rõ viewport 3D vẽ cửa
            # (Vẫn luôn nổi trên màn hình, không bị chìm)
            compact_dialog_for_drawing

            activate_tool(config, :rectangle)
          rescue => e
            UI.messagebox("Lỗi khởi động công cụ vẽ:\n#{e.message}\n#{e.backtrace.first}")
          end
        end

        # 2. Đặt cửa 1 Click (Place by 1 click theo W x H)
        dialog.add_action_callback("start_place") do |_action_context, config_param|
          begin
            config = parse_cfg.call(config_param)
            @current_config = config

            compact_dialog_for_drawing
            activate_tool(config, :one_click)
          rescue => e
            UI.messagebox("Lỗi khởi động công cụ đặt cửa:\n#{e.message}\n#{e.backtrace.first}")
          end
        end

        # 3. Vẽ theo Mặt đang chọn trong SketchUp (Face-based Window)
        dialog.add_action_callback("draw_from_selected_face") do |_action_context, config_param|
          begin
            config = parse_cfg.call(config_param)
            model = Sketchup.active_model
            sel = model ? model.selection : nil
            faces = sel ? sel.grep(Sketchup::Face) : []

            if faces.empty?
              UI.messagebox("Vui lòng chọn một Mặt Phẳng (Face) trên tường trong mô hình trước khi bấm nút này!")
              next
            end

            target_face = faces.first
            created = DoorBuilder.build_from_face(model, target_face, config)
            if created
              UI.messagebox("✅ Đã tạo cửa tự động khớp theo mặt phẳng đã chọn!")
            end
          rescue => e
            UI.messagebox("Lỗi khi tạo cửa từ mặt phẳng:\n#{e.message}")
          end
        end

        # 4. Thu phóng kích thước cửa sổ (Full Mode ↔ Mini Mode)
        dialog.add_action_callback("toggle_window_size") do |_action_context, is_mini|
          if is_mini.to_s == "true"
            dialog.set_size(MINI_WIDTH, MINI_HEIGHT)
          else
            dialog.set_size(FULL_WIDTH, FULL_HEIGHT)
          end
        end

        # 5. Thước đo lấy kích thước trực tiếp từ mô hình
        dialog.add_action_callback("measure_dimension") do |_action_context, target_field|
          model = Sketchup.active_model
          if model
            sel = model.selection
            if sel && !sel.empty?
              bb = sel.bounds
              dist_mm = (target_field == 'width' ? bb.width : bb.height).to_mm.round
              dialog.execute_script("setMeasuredDimension('#{target_field}', #{dist_mm});")
            else
              UI.messagebox("Mẹo: Chọn một cạnh hoặc đối tượng trong mô hình rồi bấm nút Thước đo để lấy kích thước tự động.")
            end
          end
        end

        # 6. Đổi góc mở cửa trên mô hình
        dialog.add_action_callback("toggle_door_interactive") do |_action_context, angle_val|
          begin
            model = Sketchup.active_model
            next unless model
            sel = model.selection
            door_groups = sel.grep(Sketchup::Group).select { |g| g.attribute_dictionary("Cao_SmartDoor") }

            if door_groups.empty?
              UI.messagebox("Vui lòng chọn cửa đã vẽ trong mô hình để đổi góc mở!")
              next
            end

            target_angle = angle_val.to_f
            model.start_operation("Đổi góc mở cửa", true)
            door_groups.each do |grp|
              dict = grp.attribute_dictionary("Cao_SmartDoor")
              dict["SwingAngle"] = target_angle
            end
            model.commit_operation
            UI.messagebox("✅ Đã cập nhật góc mở #{target_angle}° cho cửa đang chọn!")
          rescue => e
            UI.messagebox("Lỗi: #{e.message}")
          end
        end

        # 7. Đóng dialog
        dialog.add_action_callback("close") do |_action_context|
          dialog.close
        end

        # 8. Xuất sang Revit trực tiếp từ giao diện HTML
        dialog.add_action_callback("export_to_revit") do |_action_context, cat_hint|
          hint = (cat_hint && !cat_hint.to_s.empty?) ? cat_hint.to_s : "Door"
          CaoStructural::RevitPrep.run_clean_and_export(silent: false, category_hint: hint)
        end
      end

      # Thu nhỏ dialog và dời góc phải màn hình khi người dùng bấm Vẽ để không chắn tầm nhìn 3D
      def compact_dialog_for_drawing
        return unless @dialog
        @dialog.execute_script("document.body.classList.add('drawing-mode');") rescue nil
        @dialog.bring_to_front
      end

      # Kích hoạt Custom Tool trong SketchUp
      def activate_tool(config, mode)
        model = Sketchup.active_model
        unless model
          UI.messagebox("Vui lòng mở một file SketchUp trước khi vẽ cửa!")
          return
        end

        @tool = RectangleTool.new(config, method(:on_door_created), mode)
        model.select_tool(@tool)
        @dialog.bring_to_front if @dialog
      end

      def on_door_created(created_group)
        # Giữ dialog luôn hiển thị nổi sau khi tạo xong
        @dialog.bring_to_front if @dialog
      end

      def close_dialog
        @dialog.close if @dialog && @dialog.visible?
      end

    end
  end
end
