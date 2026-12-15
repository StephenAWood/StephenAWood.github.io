# Run ruby _scripts/build_thumbnails.rb after adding or replacing gallery photos.
# Requires macOS sips and cwebp (brew install webp). Commit the generated files
# under images/thumbnails so GitHub Pages can serve them without a build plugin.
require "fileutils"

Dir.chdir(File.expand_path("../images", __dir__))
Dir.glob("photography/**/*").sort.each do |photo|
  next unless File.file?(photo) && photo.match?(/\.(jpe?g|png|webp)\z/i)

  info = IO.popen(["sips", "-g", "pixelWidth", "-g", "pixelHeight", photo], &:read)
  width = Integer(info[/pixelWidth: (\d+)/, 1])
  height = Integer(info[/pixelHeight: (\d+)/, 1])

  # Match the gallery's centred, square object-fit: cover crop.
  side = [width, height].min
  x = (width - side) / 2
  y = (height - side) / 2
  [360, 720].each do |size|
    output = photo.sub("photography/", "thumbnails/#{size}/") + ".webp"
    FileUtils.mkdir_p(File.dirname(output))
    system("cwebp", "-quiet", "-q", "80", "-crop", *[x, y, side, side].map(&:to_s),
           "-resize", size.to_s, size.to_s, photo, "-o", output, exception: true)
  end
end
