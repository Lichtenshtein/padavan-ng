SRC_VER=0.15.1b
SRC_NAME=libid3tag-$(SRC_VER)

all: extract_test config_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		tar xJf $(SRC_NAME).tar.xz ; \
		chmod +x $(SRC_NAME)/configure $(SRC_NAME)/config.sub $(SRC_NAME)/config.guess $(SRC_NAME)/install-sh $(SRC_NAME)/missing $(SRC_NAME)/mkinstalldirs ; \
		sed -i 's/\r$$//' $(SRC_NAME)/configure $(SRC_NAME)/config.sub $(SRC_NAME)/config.guess $(SRC_NAME)/install-sh $(SRC_NAME)/missing $(SRC_NAME)/mkinstalldirs ; \
		if [ -d "$(shell pwd)"/patches ]; then \
			find "$(shell pwd)"/patches -type f -name "*.patch" -print0 \
			  | sort -z \
			  | xargs -r -t -0 -n 1 patch -d $(SRC_NAME) -p1 -i; \
		fi; \
	fi )

config_test:
	( if [ -f ./config_done ]; then \
		echo "the same configuration"; \
	else \
		make configure && touch config_done; \
	fi ) 

configure:
	( cd $(SRC_NAME) ; \
	./configure \
		--prefix= \
		--disable-debugging \
		--disable-profiling \
		$(if $(LIBS_BUILD_SHARED),--disable-static,--enable-static) \
		$(if $(LIBS_BUILD_SHARED),--enable-shared,--disable-shared) \
		--host=$(HOST_TARGET) \
		--build=$(HOST_BUILD) ; \
	)

clean:
	if [ -f $(SRC_NAME)/Makefile ] ; then \
		$(MAKE) -C $(SRC_NAME) distclean ; \
	fi ; \
	rm -f config_done

install:
	$(MAKE) -C $(SRC_NAME) install DESTDIR=$(STAGEDIR)

romfs:
ifeq ($(LIBS_BUILD_SHARED),y)
	cp -fP $(DESTDIR)/lib/libid3tag.so* $(ROMFSDIR)/lib ;
endif
