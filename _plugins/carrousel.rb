Jekyll::Hooks.register :documents, :post_render do |doc|
  if ['feed.json', 'rss.xml'].include?(File.basename(doc.path))
    doc.output = doc.output.gsub(
      /<!-- carrousel -->(.*?)<!-- fin-carrousel -->/m
    ) do |match|
      block = $1
      slides = block.scan(/<figure[\s\S]*?<\/figure>/)
      slides.join
    end
    next
  end
  doc.output = doc.output.gsub(
    /<!-- carrousel -->(.*?)<!-- fin-carrousel -->/m
  ) do |match|
    block = $1

    slides = block.scan(/<figure[\s\S]*?<\/figure>/)

    next match if slides.empty?

    slides = slides.map do |figure|
      figure.gsub(/class="([^"]*)"/) do
        classes = $1.split(' ').map { |c| "carrousel_#{c}" }.join(' ')
        "class=\'#{classes}\'"
      end
    end

    radios = slides.map.with_index(1) do |_, i|
      checked = i == 1 ? 'checked' : ''
      "<input type='radio' name='slide' id='s#{i}' #{checked}>"
    end

    slide_divs = slides.map do |figure|
      "<div class='carrousel_slide'>#{figure}</div>"
    end

    dots = slides.map.with_index(1) do |_, i|
      active = i == 1 ? 'class=\'active\'' : ''
      "<label for='s#{i}' #{active}></label>"
    end

    <<~HTML
      <div class='carrousel'>
        #{radios.join}
        <div class='carrousel_track'>
          <div class='carrousel_slides'>
            #{slide_divs.join}
          </div>
        </div>
        <div class='carrousel_dots'>
          #{dots.join}
        </div>
      </div>
    HTML
  end
end