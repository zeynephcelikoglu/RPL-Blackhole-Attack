CONTIKI_PROJECT = udp-server udp-client malicious
all: $(CONTIKI_PROJECT)

CONTIKI = ../..
include $(CONTIKI)/Makefile.include