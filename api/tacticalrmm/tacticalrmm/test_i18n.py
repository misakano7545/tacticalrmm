from django.conf import settings
from django.test import SimpleTestCase
from django.utils import translation

from checks.models import thresholds_text
from tacticalrmm.constants import CheckType


class TestI18n(SimpleTestCase):
    def test_check_type_labels_translated(self):
        with translation.override("zh-hans"):
            self.assertEqual(CheckType.DISK_SPACE.label, "磁盘空间检查")
            self.assertEqual(CheckType.EVENT_LOG.label, "事件日志检查")
        with translation.override("en"):
            self.assertEqual(CheckType.DISK_SPACE.label, "Disk Space Check")

    def test_backend_strings_translated_to_zh_hans(self):
        with translation.override("zh-hans"):
            self.assertEqual(translation.gettext("Failed"), "失败")
            self.assertEqual(
                translation.gettext("%(check)s Failed") % {"check": "Disk Space"},
                "Disk Space 失败",
            )
            self.assertEqual(thresholds_text(80, 90), " 警告阈值：80% 错误阈值：90%")
            self.assertEqual(
                translation.gettext(" - Free: %(percent)s%%, %(text)s")
                % {"percent": 42, "text": ""},
                " - 可用空间：42%，",
            )

    def test_english_remains_default(self):
        with translation.override("en"):
            self.assertEqual(translation.gettext("Failed"), "Failed")
            self.assertEqual(thresholds_text(80, None), " Warning Threshold: 80%")

    def test_i18n_settings_enabled(self):
        self.assertTrue(settings.USE_I18N)
        self.assertEqual(
            dict(settings.LANGUAGES), {"en": "English", "zh-hans": "简体中文"}
        )
        self.assertIn("django.middleware.locale.LocaleMiddleware", settings.MIDDLEWARE)
