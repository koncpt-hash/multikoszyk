# Builds index.html and wireframe.html from index.src.html and wireframe.src.html:
# single files (images inside) that work on Vercel and when downloaded from OneDrive and opened with a double click.
# Edit only the .src.html files, then run:  ruby build.rb
require 'json'
require 'base64'
Dir.chdir(__dir__)

MIME = { 'svg' => 'image/svg+xml', 'png' => 'image/png', 'jpg' => 'image/jpeg', 'jpeg' => 'image/jpeg', 'webp' => 'image/webp', 'gif' => 'image/gif' }
assets = {}
Dir.glob('assets/**/*.*').sort.each do |f|
  mime = MIME[File.extname(f).delete('.').downcase] or next
  assets[f] = "data:#{mime};base64,#{Base64.strict_encode64(File.binread(f))}"
end

# Links between the two pages become ?p (prototype) / ?wf (wireframe) on the same file
proto = File.read('index.src.html', encoding: 'utf-8')
  .gsub('href="wireframe.html"', 'href="?wf"')
wire = File.read('wireframe.src.html', encoding: 'utf-8')
  .gsub('wireframe.html?', '?wf&').gsub('wireframe.html#', '?wf#')
  .gsub('href="index.html"', 'href="?p"').gsub('index.html?', '?p&')

js = ->(o) { JSON.generate(o).gsub('</', '<\/') }

# Runs first in the written page: swaps asset paths built at runtime (img src, style) for the embedded images
BOOT = <<~'JS'.gsub(/\n\s*/, '')
  <script>(function(){var A=window.__OFF_A;
  function fx(s){return s&&s.indexOf('assets/')>-1?s.replace(/(?:\.\/)?assets\/[\w\-\/.%]+?\.(?:svg|png|jpe?g|webp|gif)/g,function(m){return A[m.replace(/^\.\//,'')]||m}):s}
  function fix(n){if(n.nodeType!==1)return;var s,f;if(n.tagName==='IMG'){s=n.getAttribute('src');f=fx(s);if(f!==s)n.setAttribute('src',f)}s=n.getAttribute('style');if(s){f=fx(s);if(f!==s)n.setAttribute('style',f)}}
  new MutationObserver(function(ms){ms.forEach(function(m){if(m.type==='attributes')fix(m.target);else m.addedNodes.forEach(function(n){if(n.nodeType===1){fix(n);n.querySelectorAll('img,[style]').forEach(fix)}})})}).observe(document.documentElement,{subtree:true,childList:true,attributes:true,attributeFilter:['src','style']});
  })();</script>
JS

def loader(title, default_wf, assets_js, proto_js, wire_js, boot)
  <<~HTML
    <!DOCTYPE html>
    <html lang="pl"><head><meta charset="utf-8"><title>#{title}</title></head>
    <body style="font:14px sans-serif;padding:24px">Ładowanie prototypu…
    <script>window.__OFF_A=#{assets_js};</script>
    <script>window.__OFF_P=#{proto_js};window.__OFF_W=#{wire_js};window.__OFF_B=#{JSON.generate(boot).gsub('</', '<\/')};</script>
    <script>addEventListener('load',function(){
      var q=location.search,wf=/[?&]wf\\b/.test(q)||(#{default_wf}&&!/[?&]p\\b/.test(q));
      var A=window.__OFF_A,h=wf?window.__OFF_W:window.__OFF_P;
      h=h.replace(/(?:\\.\\/)?assets\\/[\\w\\-\\/.%]+?\\.(?:svg|png|jpe?g|webp|gif)/g,function(m){return A[m.replace(/^\\.\\//,'')]||m});
      h=h.replace(/<head>/i,'<head>'+window.__OFF_B);
      document.open();document.write(h);document.close();
    });</script>
    </body></html>
  HTML
end


a, p, w = js[assets], js[proto], js[wire]
File.write('index.html', loader('Multikoszyk – prototyp', false, a, p, w, BOOT))
File.write('wireframe.html', loader('Multikoszyk – wireframe', true, a, p, w, BOOT))
puts "OK: #{assets.size} obrazków; " + %w[index.html wireframe.html].map { |f| "#{f} #{(File.size(f) / 1048576.0).round(1)} MB" }.join(', ')
