package lk.essypos.app.core.locale

import android.content.Context
import android.content.res.Configuration
import java.util.Locale

enum class AppLanguage(val tag: String, val nativeLabel: String) {
    ENGLISH("en", "English"),
    SINHALA("si", "සිංහල"),
    TAMIL("ta", "தமிழ்");

    companion object {
        fun fromTag(tag: String?): AppLanguage =
            entries.firstOrNull { it.tag.equals(tag, ignoreCase = true) } ?: ENGLISH
    }
}

/**
 * Lightweight, dependency-free offline language preference & Context configuration helper.
 * Works identically on Android 8.0 (API 26) through Android 14+ without AppCompat bloat.
 */
object LocalePreferenceManager {
    private const val PREFS_NAME = "essy_pos_locale_prefs"
    private const val KEY_LANGUAGE_TAG = "selected_language_tag"

    fun getSavedLanguage(context: Context): AppLanguage {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return AppLanguage.fromTag(prefs.getString(KEY_LANGUAGE_TAG, AppLanguage.ENGLISH.tag))
    }

    fun saveLanguage(context: Context, language: AppLanguage) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_LANGUAGE_TAG, language.tag)
            .apply()
    }

    fun wrapContext(base: Context, language: AppLanguage = getSavedLanguage(base)): Context {
        val locale = Locale.forLanguageTag(language.tag)
        Locale.setDefault(locale)
        val config = Configuration(base.resources.configuration)
        config.setLocale(locale)
        return base.createConfigurationContext(config)
    }
}
