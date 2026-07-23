TARGET := iphone:clang:latest:14.0
INSTALL_TARGET_PROCESSES = JDMobile

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = JDCookieGrabber

JDCookieGrabber_FILES = Tweak.x
JDCookieGrabber_CFLAGS = -fobjc-arc
JDCookieGrabber_FRAMEWORKS = UIKit Foundation WebKit

include $(THEOS)/makefiles/tweak.mk
