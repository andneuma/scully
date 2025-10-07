module SchoolsHelper
  # Render student stats from structured JSON data
  def render_student_stats(school)
    if school.students_stats_data.present? && school.students_stats_data.is_a?(Hash)
      render_table_from_structured_json(school.students_stats_data, include_total: true)
    else
      ''
    end
  end
  
  # Render teacher stats from structured JSON data
  def render_teacher_stats(school)
    if school.teachers_stats_data.present? && school.teachers_stats_data.is_a?(Hash)
      render_table_from_structured_json(school.teachers_stats_data, include_total: true)
    else
      ''
    end
  end
  
  # Render demand statistics
  def render_demand_stats(school)
    demand = school.current_demand
    return '' unless demand
    
    html = ''
    
    # School year as headline
    html += "<h5 class=\"mb-3\">#{t('schools.demand_stats.school_year')} #{demand.school_year}</h5>"
    
    # Available spots
    if demand.available_spots.present?
      html += "<div class=\"mb-2\">"
      html += "<span class=\"text-muted\">#{t('schools.demand_stats.available_spots')}:</span> "
      html += "<span class=\"fw-bold\">#{demand.available_spots}</span>"
      html += "</div>"
    end
    
    # First choices
    if demand.first_choices.present?
      html += "<div class=\"mb-2\">"
      html += "<span class=\"text-muted\">#{t('schools.demand_stats.first_choices')}:</span> "
      html += "<span class=\"fw-bold\">#{demand.first_choices}</span>"
      html += "</div>"
    end
    
    # Demand ratio
    if demand.demand_ratio.present?
      # Color coding based on demand
      ratio_class = if demand.oversubscribed?
        'text-danger'
      elsif demand.demand_ratio >= 80
        'text-warning'
      else
        'text-success'
      end
      
      # Status indicator
      status_text = if demand.oversubscribed?
        t('schools.demand_stats.oversubscribed')
      elsif demand.demand_ratio >= 80
        t('schools.demand_stats.high_demand')
      else
        t('schools.demand_stats.moderate_demand')
      end
      
      html += "<div class=\"mb-2\">"
      html += "<span class=\"text-muted\">#{t('schools.demand_stats.demand_ratio')}:</span> "
      html += "<span class=\"fw-bold #{ratio_class}\">#{demand.demand_ratio}%</span>"
      html += "</div>"
      html += "<div class=\"text-muted small\">#{status_text}</div>"
    end
    
    html.html_safe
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
    
    # Source links are now displayed in the contact box
    
    html.html_safe
  end
end
