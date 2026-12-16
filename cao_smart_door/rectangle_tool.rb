# ==============================================================================
# CAO DOOR & WINDOW - INTERACTIVE PICK TOOL CHO SKETCHUP (NÂNG CẤP)
# Hỗ trợ 2 chế độ:
# 1. Quét vùng 2 điểm (Rectangle Pick 2 Points)
# 2. Đặt cửa 1 click (Place by 1 Click theo kích thước W x H đã nhập)
# Tự động bắt Face tường để đục thủng tường (Wall Puncher như DBUR_Windows)
# ==============================================================================

require 'sketchup.rb'

module CaoStructural
  module SmartDoor
    class RectangleTool
      def initialize(config = nil, on_complete_callback = nil, mode = :rectangle)
        @config = config || {}
        @on_complete_callback = on_complete_callback
        @mode = mode # :rectangle hoặc :one_click
        @state = 0
        @ip1 = Sketchup::InputPoint.new
        @ip2 = Sketchup::InputPoint.new
        @pt1 = nil
        @pt2 = nil
        @normal = nil
        @target_face = nil
      end

      def update_config(new_config)
        @config = new_config
      end

      def set_mode(mode)
        @mode = mode
        reset
      end

      def reset
        @state = 0
        @pt1 = nil
        @pt2 = nil
        @normal = nil
        @target_face = nil
        update_status
      end

      def activate
        reset
        Sketchup.active_model.active_view.invalidate rescue nil
      end

      def onSetCursor
        UI.set_cursor(632) rescue nil # Con trỏ tâm ngắm Crosshair chuẩn xác
      end

      def deactivate(view)
        view.invalidate if view
      end

      def resume(view)
        update_status
        view.invalidate if view
      end

      def update_status
        if @mode == :one_click
          w = @config['width_mm'] || 900
          h = @config['height_mm'] || 2200
          Sketchup.status_text = "📍 [Cao Door & Window]: Bấm chuột lên mặt tường để ĐẶT CỬA ngay (Kích thước: #{w} × #{h} mm). Nhấn ESC để thoát."
        else
          if @state == 0
            Sketchup.status_text = "🚪 [Cao Door & Window]: Bấm chọn ĐIỂM GÓC THỨ NHẤT trên mặt tường để quét vùng vẽ cửa."
          else
            Sketchup.status_text = "🚪 [Cao Door & Window]: Rê chuột và bấm ĐIỂM GÓC THỨ HAI để dựng cửa 3D (Nhấn ESC để hủy)."
          end
        end
      end

      def onMouseMove(flags, x, y, view)
        if @mode == :one_click
          @ip1.pick(view, x, y)
          view.tooltip = @ip1.tooltip if @ip1.valid?
          @pt1 = @ip1.position
          @normal = @ip1.face ? @ip1.face.normal : nil
          @target_face = @ip1.face
        else
          if @state == 0
            @ip1.pick(view, x, y)
            view.tooltip = @ip1.tooltip if @ip1.valid?
          else
            @ip2.pick(view, x, y, @ip1)
            view.tooltip = @ip2.tooltip if @ip2.valid?
            @pt2 = @ip2.position

            if @pt1 && @pt2
              w_mm, h_mm = calculate_dims_mm(@pt1, @pt2, @normal)
              Sketchup.status_text = "🚪 [Cao Door & Window]: Chọn góc đối diện -> Rộng: #{w_mm.round} mm | Cao: #{h_mm.round} mm (Nhấn ESC để hủy)."
            end
          end
        end
        view.invalidate
      end

      def onLButtonDown(flags, x, y, view)
        model = Sketchup.active_model
        return unless model

        if @mode == :one_click
          # Chế độ đặt 1 click
          @ip1.pick(view, x, y)
          if @ip1.valid?
            pt = @ip1.position
            norm = @ip1.face ? @ip1.face.normal : nil
            target_f = @ip1.face

            created_grp = DoorBuilder.build_from_point(model, pt, norm, @config, target_f)
            if created_grp
              UI.beep rescue nil
              Sketchup.status_text = "✅ [Cao Door & Window]: Đã đặt cửa '#{@config['mark'] || 'D1'}' thành công! Tiếp tục bấm để đặt thêm hoặc bấm ESC để thoát."
              @on_complete_callback.call(created_grp) if @on_complete_callback
            end
          end

        else
          # Chế độ quét vùng chữ nhật 2 điểm
          if @state == 0
            @ip1.pick(view, x, y)
            if @ip1.valid?
              @pt1 = @ip1.position
              @target_face = @ip1.face
              @normal = @target_face ? @target_face.normal : nil
              @state = 1
              update_status
            end
          elsif @state == 1
            @ip2.pick(view, x, y, @ip1)
            if @ip2.valid?
              @pt2 = @ip2.position

              # Nếu click 2 điểm trùng nhau (< 10mm) -> tự động dùng kích thước mặc định W x H
              if @pt1.distance(@pt2) < 10.0.mm
                def_w = (@config['width_mm'] || 900.0).mm
                def_h = (@config['height_mm'] || 2200.0).mm
                up = Geom::Vector3d.new(0, 0, 1)
                right = @normal ? (@normal * up).normalize : Geom::Vector3d.new(1, 0, 0)
                @pt2 = @pt1.offset(right, def_w).offset(up, def_h)
              end

              # Dựng cửa 3D
              created_grp = DoorBuilder.build_from_rect(model, @pt1, @pt2, @normal, @config, @target_face)
              if created_grp
                UI.beep rescue nil
                Sketchup.status_text = "✅ [Cao Door & Window]: Đã vẽ cửa '#{@config['mark'] || 'D1'}' thành công! Tiếp tục quét vùng để vẽ tiếp hoặc bấm Phím Cách để kết thúc."
                @on_complete_callback.call(created_grp) if @on_complete_callback
              end

              reset
              view.invalidate
            end
          end
        end
      end

      def onKeyDown(key, repeat, flags, view)
        if key == 27 # ESC
          if @state == 1
            reset
            view.invalidate
          else
            Sketchup.active_model.select_tool(nil)
          end
        end
      end

      # Vẽ đường dẫn Live Rubberband trong Viewport
      def draw(view)
        if @mode == :one_click && @pt1
          # Vẽ khung preview kích thước W x H tại vị trí con trỏ chuột
          up = Geom::Vector3d.new(0, 0, 1)
          right = (@normal && @normal.valid? && @normal.z.abs < 0.95) ? (@normal * up).normalize : Geom::Vector3d.new(1, 0, 0)
          w = (@config['width_mm'] || 900.0).mm
          h = (@config['height_mm'] || 2200.0).mm
          p0 = @pt1
          p1 = p0.offset(right, w)
          p2 = p1.offset(up, h)
          p3 = p0.offset(up, h)
          pts = [p0, p1, p2, p3]

          view.drawing_color = Sketchup::Color.new(2, 132, 199, 50)
          view.draw(GL_POLYGON, pts)
          view.drawing_color = Sketchup::Color.new(2, 132, 199, 255)
          view.line_width = 2
          view.draw(GL_LINE_LOOP, pts)
          return
        end

        @ip1.draw(view) if @ip1.valid? && @state == 0
        @ip2.draw(view) if @ip2.valid? && @state == 1

        if @state == 1 && @pt1 && @pt2
          pts = get_rect_corners(@pt1, @pt2, @normal)
          if pts && pts.size == 4
            view.drawing_color = Sketchup::Color.new(2, 132, 199, 65)
            view.draw(GL_POLYGON, pts)

            view.drawing_color = Sketchup::Color.new(2, 132, 199, 255)
            view.line_width = 3
            view.draw(GL_LINE_LOOP, pts)

            view.drawing_color = Sketchup::Color.new(56, 189, 248, 160)
            view.line_width = 1.5
            view.draw(GL_LINES, [pts[0], pts[2], pts[1], pts[3]])

            w_mm, h_mm = calculate_dims_mm(@pt1, @pt2, @normal)
            screen_pt = view.screen_coords(@pt2)
            label = " #{w_mm.round} × #{h_mm.round} mm"
            view.draw_text(screen_pt, label, { :color => Sketchup::Color.new(2, 132, 199), :size => 13, :bold => true })
          end
        end
      end

      def get_rect_corners(p1, p2, norm)
        up = Geom::Vector3d.new(0, 0, 1)

        if norm && norm.valid? && (norm.z.abs < 0.95)
          wall_norm = norm.normalize
          w_vec = (wall_norm * up).normalize
        else
          dx = p2.x - p1.x
          dy = p2.y - p1.y
          w_vec = (Math.sqrt(dx*dx + dy*dy) > 0.01) ? Geom::Vector3d.new(dx, dy, 0).normalize : Geom::Vector3d.new(1, 0, 0)
        end

        v_diag = p2 - p1
        proj_w = v_diag % w_vec
        proj_h = v_diag % up

        corner0 = p1
        corner1 = p1.offset(w_vec, proj_w)
        corner2 = corner1.offset(up, proj_h)
        corner3 = p1.offset(up, proj_h)

        [corner0, corner1, corner2, corner3]
      rescue => _
        nil
      end

      def calculate_dims_mm(p1, p2, norm)
        corners = get_rect_corners(p1, p2, norm)
        if corners && corners.size == 4
          w = corners[0].distance(corners[1]).to_mm
          h = corners[0].distance(corners[3]).to_mm
          [w, h]
        else
          [0.0, 0.0]
        end
      end

    end
  end
end
