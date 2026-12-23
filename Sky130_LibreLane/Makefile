# Flujo RTL -> GDS del contador en sky130 con LibreLane.
# Uso:  make          -> flujo completo (logs en la terminal)
#       make gui      -> flujo completo abriendo la GUI de OpenROAD en cada paso
#                        (cierra la ventana para que siga al paso siguiente)
#       make openroad -> abre el último layout en la GUI de OpenROAD
#       make 3d       -> vista 3D (2.5D) del GDS final en KLayout (ZSCALE=5 exagera altura)
#       make 3d ZONA="50 50 56 56" -> solo esa ventana (µm): transistores en detalle
#       make klayout  -> abre el último GDS en KLayout
#       make clean    -> borra runs/

LIBRELANE_DIR ?= $(HOME)/librelane
NIX_PROFILE   := /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
SHELL         := /bin/bash
# Se quita LD_LIBRARY_PATH: el KLayout local de ~/.bashrc rompe el de Nix.
LL             = . $(NIX_PROFILE); env -u LD_LIBRARY_PATH nix-shell $(LIBRELANE_DIR)/shell.nix --run

.PHONY: run gui 3d openroad klayout clean

run:
	$(LL) "librelane config.json"

gui:
	$(LL) "_OPENROAD_GUI=1 librelane config.json"

openroad:
	$(LL) "librelane --last-run --flow OpenInOpenROAD config.json"

3d:
	ZONA="$(ZONA)" scripts/ver3d.sh "" $(or $(ZSCALE),1)

klayout:
	$(LL) "librelane --last-run --flow OpenInKLayout config.json"

clean:
	rm -rf runs
