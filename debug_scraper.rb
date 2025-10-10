#!/usr/bin/env ruby

require 'nokogiri'
require 'open-uri'

puts "🔍 Debugging Gemeinschaftsschulen scraper..."
puts "=" * 60

url = 'https://www.sekundarschulen-berlin.de/gemeinschaftsschulen'
doc = Nokogiri::HTML(URI.open(url))

puts "📋 Analyzing all links found on the page:"
puts "=" * 60

school_links = []
doc.css('table tr').each do |row|
  cells = row.css('td')
  next if cells.length < 1
  
  cell = cells[0]
  link = cell.at_css('a')
  next unless link
  
  school_name = link.text.strip
  href = link['href']
  
  puts "Found link: '#{school_name}' -> #{href}"
  
  # Check if this looks like a school link
  if href&.match?(/^\/[a-z-]+$/) && 
     school_name.length > 5 && 
     !school_name.match?(/Navigation|Karte|Statistik|Links|Berufliche|Volkshochschul|Zum Seitenanfang|Markt der Oberschulen|Sekundarschulen|Privatgymnasien|Home|Gymnasien|Direkt|Inhalt/i)
    
    puts "  ✅ VALID SCHOOL: #{school_name}"
    school_links << school_name
  else
    puts "  ❌ INVALID (filtered out): #{school_name}"
  end
end

puts "\n📊 Results:"
puts "  Total links found: #{doc.css('table tr').count}"
puts "  Valid schools: #{school_links.count}"
puts "  Invalid entries: #{doc.css('table tr').count - school_links.count}"

puts "\n🔍 Invalid entries that were filtered out:"
doc.css('table tr').each do |row|
  cells = row.css('td')
  next if cells.length < 1
  
  cell = cells[0]
  link = cell.at_css('a')
  next unless link
  
  school_name = link.text.strip
  href = link['href']
  
  # Check if this would be filtered out
  if !href&.match?(/^\/[a-z-]+$/) || 
     school_name.length <= 5 || 
     school_name.match?(/Navigation|Karte|Statistik|Links|Berufliche|Volkshochschul|Zum Seitenanfang|Markt der Oberschulen|Sekundarschulen|Privatgymnasien|Home|Gymnasien|Direkt|Inhalt/i)
    
    puts "  - '#{school_name}' (href: #{href})"
  end
end
