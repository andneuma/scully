module SchoolsHelper
  # Render student stats from JSON data (preferred) or fallback to HTML
  def render_student_stats(school)
    if school.students_stats_data.present? && school.students_stats_data.is_a?(Hash)
      render_table_from_structured_json(school.students_stats_data, include_total: true)
    elsif school.students_stats_data.present? && school.students_stats_data.is_a?(Array)
      render_student_stats_from_json(school.students_stats_data) # Old format fallback
    elsif school.students_stats.present?
      render_student_stats_from_html(school.students_stats)
    else
      ''
    end
  end
  
  # Render teacher stats from JSON data (preferred) or fallback to HTML
  def render_teacher_stats(school)
    if school.teachers_stats_data.present? && school.teachers_stats_data.is_a?(Hash)
      render_table_from_structured_json(school.teachers_stats_data, include_total: true)
    elsif school.teachers_stats_data.present? && school.teachers_stats_data.is_a?(Array)
      render_teacher_stats_from_json(school.teachers_stats_data) # Old format fallback
    elsif school.teachers_stats.present?
      render_teacher_stats_from_html(school.teachers_stats)
    else
      ''
    end
  end
  
  private
  
  # Universal table renderer for structured JSON format (Option 1)
  def render_table_from_structured_json(data, include_total: false)
    return '' unless data.is_a?(Hash) && data['columns'] && data['rows']
    
    html = ''
    
    # Caption
    html += "<h5 class=\"mb-3\">#{data['caption']}</h5>" if data['caption']
    
    columns = data['columns']
    rows = data['rows']
    
    # Header row
    html += '<div class="d-flex fw-bold border-bottom border-2 py-2 bg-light">'
    columns.each_with_index do |col, index|
      col_name = col['name']
      align = col['align'] == 'right' ? 'text-end' : ''
      width = index == 0 ? 'flex-fill' : "min-width: #{index == columns.length - 1 ? '80px' : '100px'};"
      
      if index == 0
        html += "<div class=\"#{align} flex-fill\">#{col_name}</div>"
      else
        html += "<div class=\"#{align}\" style=\"#{width}\">#{col_name}</div>"
      end
    end
    html += '</div>'
    
    # Data rows
    rows.each do |row|
      html += '<div class="d-flex border-bottom py-2">'
      row.each_with_index do |value, index|
        col = columns[index]
        align = col['align'] == 'right' ? 'text-end' : ''
        width = index == 0 ? 'flex-fill' : "min-width: #{index == columns.length - 1 ? '80px' : '100px'};"
        
        # Add % for percent type
        display_value = col['type'] == 'percent' ? "#{value}%" : value
        
        if index == 0
          html += "<div class=\"flex-fill\">#{display_value}</div>"
        elsif index == columns.length - 1
          html += "<div class=\"#{align} fw-bold\" style=\"#{width}\">#{display_value}</div>"
        else
          html += "<div class=\"#{align} text-muted\" style=\"#{width}\">#{display_value}</div>"
        end
      end
      html += '</div>'
    end
    
    # Total row (if present and include_total is true)
    if include_total && data['totals'].present?
      totals = data['totals']
      html += '<div class="d-flex border-top border-2 py-2 fw-bold">'
      totals.each_with_index do |value, index|
        col = columns[index]
        align = col['align'] == 'right' ? 'text-end' : ''
        width = index == 0 ? 'flex-fill' : "min-width: #{index == columns.length - 1 ? '80px' : '100px'};"
        
        if index == 0
          html += "<div class=\"flex-fill\">#{value}</div>"
        else
          html += "<div class=\"#{align}\" style=\"#{width}\">#{value}</div>"
        end
      end
      html += '</div>'
    end
    
    # Calculate and add total for student stats (if not present)
    if include_total && !data['totals'].present? && columns.length == 2 && columns[1]['type'] == 'number'
      total = rows.sum { |row| row[1].to_i }
      html += '<div class="d-flex border-top border-2 py-2 fw-bold">'
      html += "<div class=\"flex-fill\">#{t('schools.student_stats.total')}</div>"
      if total > 0
        html += "<div class=\"text-end\" style=\"min-width: 80px;\">#{total} #{t('schools.student_stats.students')}</div>"
      else
        html += "<div class=\"text-end\" style=\"min-width: 80px;\">#{t('schools.table.not_available')}</div>"
      end
      html += '</div>'
    end
    
    # Source link
    if data['source_url']
      html += "<p class=\"mt-5\"><em>Quelle: <a href=\"#{data['source_url']}\" target=\"_blank\">#{data['source_url']}</a></em></p>"
    end
    
    html.html_safe
  end
  
  def render_student_stats_from_json(data)
    return '' unless data.is_a?(Array) && data.any?
    
    html = ''
    
    # Get headers from first row keys
    headers = data.first.keys
    
    # Calculate total
    total = data.sum { |row| row["Schüler*innen"].to_i }
    
    # Render as styled list (similar to before)
    html += '<div class="student-stats-list">'
    data.each do |row|
      count = row["Schüler*innen"].to_i
      if count > 0
        html += '<div class="d-flex justify-content-between align-items-center py-2 border-bottom">'
        html += "<span class=\"fw-bold\">#{row['Jahrgangsstufe']}</span>"
        html += "<span class=\"text-muted\">#{count} #{t('schools.student_stats.students')}</span>"
        html += '</div>'
      end
    end
    
    # Total row
    html += '<div class="d-flex justify-content-between align-items-center py-2 fw-bold border-top border-2">'
    html += "<span>#{t('schools.student_stats.total')}</span>"
    if total > 0
      html += "<span>#{total} #{t('schools.student_stats.students')}</span>"
    else
      html += "<span>#{t('schools.table.not_available')}</span>"
    end
    html += '</div>'
    html += '</div>'
    
    html.html_safe
  end
  
  def render_teacher_stats_from_json(data)
    return '' unless data.is_a?(Array) && data.any?
    
    html = ''
    
    # Define explicit column order (JSONB doesn't preserve order)
    column_order = ["Bezeichnung", "Weiblich (in %)", "Männlich (in %)", "Insgesamt"]
    
    # Header row - use explicit order
    html += '<div class="d-flex fw-bold border-bottom border-2 py-2 bg-light">'
    column_order.each_with_index do |header, index|
      if index == 0
        html += "<div class=\"flex-fill\">#{header}</div>"
      else
        html += "<div class=\"text-end\" style=\"min-width: #{index == column_order.length - 1 ? '80px' : '100px'};\">#{header}</div>"
      end
    end
    html += '</div>'
    
    # Data rows - use explicit column order
    data.each do |row|
      html += '<div class="d-flex border-bottom py-2">'
      column_order.each_with_index do |key, index|
        value = row[key]
        if index == 0
          html += "<div class=\"flex-fill\">#{value}</div>"
        elsif index == column_order.length - 1
          html += "<div class=\"text-end fw-bold\" style=\"min-width: 80px;\">#{value}</div>"
        else
          html += "<div class=\"text-end text-muted\" style=\"min-width: 100px;\">#{value}%</div>"
        end
      end
      html += '</div>'
    end
    
    html.html_safe
  end
  
  def render_student_stats_from_html(stats_html)
    return '' if stats_html.blank?
    
    # Convert the ActionText content to string
    html = stats_html.to_s
    
    # Replace escaped ERB tags with actual translations
    html = html.gsub("&lt;%= t('schools.student_stats.by_grade') %&gt;", t('schools.student_stats.by_grade'))
    html = html.gsub("&lt;%= t('schools.student_stats.students') %&gt;", t('schools.student_stats.students'))
    html = html.gsub("&lt;%= t('schools.student_stats.total') %&gt;", t('schools.student_stats.total'))
    html = html.gsub("&lt;%= t('schools.table.not_available') %&gt;", t('schools.table.not_available'))
    
    html.html_safe
  end
  
  def render_teacher_stats_from_html(stats_html)
    return '' if stats_html.blank?
    
    # Convert the ActionText content to string
    html = stats_html.to_s
    
    # Replace escaped ERB tags with actual translations
    html = html.gsub("&lt;%= t('schools.teacher_stats.category') %&gt;", t('schools.teacher_stats.category'))
    html = html.gsub("&lt;%= t('schools.teacher_stats.female_percent') %&gt;", t('schools.teacher_stats.female_percent'))
    html = html.gsub("&lt;%= t('schools.teacher_stats.male_percent') %&gt;", t('schools.teacher_stats.male_percent'))
    html = html.gsub("&lt;%= t('schools.teacher_stats.count') %&gt;", t('schools.teacher_stats.count'))
    html = html.gsub("&lt;%= t('schools.table.not_available') %&gt;", t('schools.table.not_available'))
    
    html.html_safe
  end
end
