module SchoolsHelper
  def render_student_stats(stats_html)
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
end
