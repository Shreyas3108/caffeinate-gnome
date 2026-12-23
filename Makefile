VERSION = 0.2.2
NAME = caffeinate-idle
ROOT = build/$(NAME)_$(VERSION)_all
.PHONY: test deb
test:
	sh tests/test.sh
deb: test
	install -Dm755 bin/$(NAME) $(ROOT)/usr/bin/$(NAME)
	ln -sfn caffeinate-idle $(ROOT)/usr/bin/caffeinate
	install -Dm644 LICENSE $(ROOT)/usr/share/doc/$(NAME)/copyright
	install -Dm644 README.md $(ROOT)/usr/share/doc/$(NAME)/README.md
	mkdir -p $(ROOT)/DEBIAN
	install -m755 packaging/preinst packaging/postrm $(ROOT)/DEBIAN/
	sed 's/@VERSION@/$(VERSION)/g' control.in > $(ROOT)/DEBIAN/control
	dpkg-deb --root-owner-group --build $(ROOT)
