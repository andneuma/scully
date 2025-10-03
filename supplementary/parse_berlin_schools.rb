#!/usr/bin/env ruby

require 'csv'
require 'nokogiri'

# Read the HTML file
html_content = File.read('supplementary/all_schools_berlin.txt')

# Parse the HTML
doc = Nokogiri::HTML(html_content)

# Find all table rows (skip the header row)
rows = doc.css('table#DataListUmkreisSchulen tr')[1..-1] # Skip first row (header)

# Prepare CSV data
csv_data = []
csv_data << ['district', 'subdistrict', 'name_of_school', 'link']

rows.each do |row|
  cells = row.css('td')
  next if cells.length < 3 # Skip rows that don't have enough data
  
  # Extract school name and link from first cell
  link_element = cells[0].css('a').first
  if link_element
    school_name = link_element.text.strip
    school_link = link_element['href']
  else
    school_name = cells[0].text.strip
    school_link = ''
  end
  
  # Extract district (Bezirk) and subdistrict (Ortsteil)
  district = cells[2].text.strip if cells[2]
  subdistrict = cells[4].text.strip if cells[4]
  
  # Only add if we have valid data
  if school_name && !school_name.empty? && district && !district.empty?
    csv_data << [district, subdistrict, school_name, school_link]
  end
end

# Write to CSV file
CSV.open('berlin_schools.csv', 'w', col_sep: ';') do |csv|
  csv_data.each do |row|
    csv << row
  end
end

puts "✅ Parsed #{csv_data.length - 1} schools and saved to berlin_schools.csv"
puts "📊 Sample entries:"
csv_data[1..5].each do |row|
  puts "  #{row[0]}; #{row[1]}; #{row[2]}; #{row[3]}"
end
