# Lanzador: abre el GDS con los colores de sky130 y ejecuta la vista 2.5D.
# ZONA="x1 y1 x2 y2" (µm) limita la vista a esa ventana del layout.
mw = RBA::MainWindow::instance
mw.load_layout(ENV["GDS"], 0) if RBA::LayoutView::current.nil?
view = RBA::LayoutView::current
view.load_layer_props(ENV["LYP"]) if ENV["LYP"] && File.exist?(ENV["LYP"])
view.max_hier
view.zoom_fit
zona = (ENV["ZONA"] || "").split.map(&:to_f)
if zona.size == 4
  view.zoom_box(RBA::DBox::new(*zona))
elsif !zona.empty?
  raise "ZONA debe ser \"x1 y1 x2 y2\" en micras"
end
RBA::Macro::new(File.join(File.dirname(__FILE__), "sky130_3d.d25")).run
