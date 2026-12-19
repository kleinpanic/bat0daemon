CC = gcc
CFLAGS ?= -O2 -Wall -Wextra
GTK_CFLAGS := $(shell pkg-config --cflags gtk+-3.0)
GTK_LIBS := $(shell pkg-config --libs gtk+-3.0)
SRC_DIR = src
INC_DIR = include
OBJ_DIR = obj
OBJS = $(OBJ_DIR)/battery_monitor.o $(OBJ_DIR)/notification.o $(OBJ_DIR)/process_monitor.o
TARGET = battery_monitor

all: $(TARGET)

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c $(wildcard $(INC_DIR)/*.h)
	@mkdir -p $(OBJ_DIR)
	$(CC) $(CFLAGS) $(GTK_CFLAGS) -I$(INC_DIR) -o $@ -c $<

$(TARGET): $(OBJS)
	$(CC) $(LDFLAGS) -o $(TARGET) $(OBJS) $(GTK_LIBS)

install: $(TARGET)
	@echo "Installing $(TARGET) to /usr/local/bin"
	install -m 755 $(TARGET) /usr/local/bin/$(TARGET)

clean:
	rm -rf $(OBJ_DIR) $(TARGET)

.PHONY: all clean install
