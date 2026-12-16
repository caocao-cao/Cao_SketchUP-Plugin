# ==============================================================================
# CAO STRUCTURAL - NHAP MO HINH TU REVIT (C:\filetam\Revit2SU.dwg) VAO (0,0,0)
# ==============================================================================

require 'sketchup.rb'
require 'json'

module CaoStructural
  module RevitImport
    DWG_PATH  = 'C:/filetam/Revit2SU.dwg'
    META_PATH = 'C:/filetam/Revit2SU_params.json'

    def self.safe_import(model, path)
      begin
        ok = model.import(path, { :merge_coplanar_faces => true })
        return ok if ok
      rescue ArgumentError, TypeError
      end
      model.import(path, false)
    end

    def self.import_from_revit
      model = Sketchup.active_model
      unless model
        UI.messagebox('Chưa mở mô hình SketchUp nào.')
        return
      end

      unless File.exist?(DWG_PATH)
        UI.messagebox("Không tìm thấy file:\n#{DWG_PATH}\n\nHãy bấm 'Xuất SketchUp' bên Revit trước!")
        return
      end

      meta = nil
      if File.exist?(META_PATH)
        begin
          meta = JSON.parse(File.read(META_PATH, encoding: 'UTF-8'))
        rescue => _e
          meta = nil
        end
      end

      model.start_operation('Nhập Từ Revit (0,0,0)', true)
      begin
        before_all = model.active_entities.to_a
        dwg_groups = meta && meta['DwgGroups'].is_a?(Array) ? meta['DwgGroups'] : []

        imported_roots = []

        if dwg_groups.any? { |g| File.exist?(File.join('C:/filetam', g['DwgFile'].to_s)) }
          dwg_groups.each do |g|
            chunk_path = File.join('C:/filetam', g['DwgFile'].to_s)
            next unless File.exist?(chunk_path)

            before_chunk = model.active_entities.to_a
            ok = safe_import(model, chunk_path)
            next unless ok

            added = model.active_entities.to_a - before_chunk
            next if added.empty?

            grp = model.active_entities.add_group(added)
            grp.name = g['GroupName'].to_s unless g['GroupName'].to_s.empty?
            grp.set_attribute('CaoRevitInfo', 'RevitGroupId', g['GroupId']) if g['GroupId']
            imported_roots << grp
          end
        else
          ok = safe_import(model, DWG_PATH)
          unless ok
            model.abort_operation
            UI.messagebox("SketchUp không import được file:\n#{DWG_PATH}")
            return
          end
          imported_roots = model.active_entities.to_a - before_all
        end

        if imported_roots.empty?
          model.abort_operation
          UI.messagebox('Không có đối tượng 3D nào được nhập từ Revit.')
          return
        end

        # Move imported geometry so its OriginOffset (or bounding box min) sits at (0, 0, 0)
        offset = meta && meta['OriginOffsetMm']
        if offset.is_a?(Array) && offset.length == 3
          vec = Geom::Vector3d.new(-offset[0].to_f.mm, -offset[1].to_f.mm, -offset[2].to_f.mm)
          model.active_entities.transform_entities(Geom::Transformation.translation(vec), imported_roots)
        else
          bb = Geom::BoundingBox.new
          imported_roots.each { |e| bb.add(e.bounds) if e.valid? }
          if bb.valid?
            vec = Geom::Vector3d.new(-bb.min.x, -bb.min.y, -bb.min.z)
            model.active_entities.transform_entities(Geom::Transformation.translation(vec), imported_roots)
          end
        end

        # Attach summary Revit metadata dictionary to root group(s)
        if meta && meta['Elements'].is_a?(Array) && meta['Elements'].any?
          by_name = {}
          meta['Elements'].each do |el|
            by_name[el['Name'].to_s] = el if el['Name']
          end

          attach_rec = lambda do |ents|
            ents.each do |ent|
              next unless ent.is_a?(Sketchup::Group) || ent.is_a?(Sketchup::ComponentInstance)
              nm = ent.name.to_s
              nm = ent.definition.name.to_s if nm.empty? && ent.respond_to?(:definition)
              if (el = by_name[nm])
                dict = 'CaoRevitInfo'
                ent.set_attribute(dict, 'ElementId', el['ElementId'])
                ent.set_attribute(dict, 'Category', el['Category'].to_s)
                ent.set_attribute(dict, 'Family', el['Family'].to_s)
                ent.set_attribute(dict, 'Type', el['Type'].to_s)
                (el['Parameters'] || {}).each do |k, v|
                  ent.set_attribute(dict, k.to_s, v.to_s)
                end
              end
              sub = ent.is_a?(Sketchup::Group) ? ent.entities : ent.definition.entities
              attach_rec.call(sub)
            end
          end
          attach_rec.call(imported_roots)
        end

        model.commit_operation
        Sketchup.status_text = "Đã nhập xong từ Revit vào tọa độ (0, 0, 0)!"
      rescue => e
        model.abort_operation
        UI.messagebox("Lỗi nhập từ Revit: #{e.message}")
      end
    end
  end
end
