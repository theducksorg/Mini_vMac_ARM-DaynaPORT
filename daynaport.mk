# Optional Mac Plus build. Reuse the generated Cocoa build rules and resources.
.PHONY: daynaport test-daynaport
daynaport: minivmac-daynaport.app/Contents/MacOS/minivmac
include Makefile

SLIRP_PREFIX ?= $(shell brew --prefix libslirp)
net_flags = -DEM_DAYNAPORT -I$(SLIRP_PREFIX)/include/slirp
net_libs = -L$(SLIRP_PREFIX)/lib -lslirp -lz
net_objects = $(filter-out bld/GLOBGLUE.o bld/PROGMAIN.o bld/SCSIEMDV.o,$(ObjFiles)) \
              bld/net-GLOBGLUE.o bld/net-PROGMAIN.o bld/net-SCSIEMDV.o \
              bld/net-dayna.o bld/net-nat.o

bld/net-%.o: src/%.c src/dayna.h src/SCSIEMDV.h cfg/CNFGGLOB.h
	$(CC) $(mk_COptions) $(net_flags) $< -o $@

minivmac-daynaport.app/Contents/MacOS/minivmac: $(net_objects) minivmac.app/Contents/MacOS/minivmac daynaport.mk
	mkdir -p $(@D)
	cp -R minivmac.app/Contents/Resources $(@D)/../
	cp minivmac.app/Contents/Info.plist minivmac.app/Contents/PkgInfo $(@D)/../
	$(CC) -o $@ $(net_objects) $(net_libs) -framework AppKit -framework AudioUnit -framework Metal -framework QuartzCore

test-daynaport: bld/net-dayna.o bld/net-nat.o
	$(CC) -Isrc tests/daynaport.c $^ $(net_libs) -o bld/test-daynaport
	bld/test-daynaport
	$(CC) -Isrc $(net_flags) -DDAYNAPORT_TEST_LOCAL tests/daynaport.c bld/net-dayna.o src/nat.c $(net_libs) -o bld/test-daynaport-local
	bld/test-daynaport-local

clean: clean-daynaport
.PHONY: clean-daynaport
clean-daynaport:
	rm -rf minivmac-daynaport.app bld/net-*.o bld/test-daynaport bld/test-daynaport-local
