package com.wiggle.myapp

import com.example.wiggle.R
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Widget écran d'accueil Wiggle.
 *
 * Lit les valeurs poussées par Flutter via home_widget (clés
 * wiggle_level / wiggle_streak / wiggle_breaks / wiggle_level_title)
 * et met à jour les TextView du layout.
 *
 * Un tap sur le widget ouvre l'app.
 */
class WiggleWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: android.appwidget.AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.wiggle_widget).apply {
                val level = widgetData.getInt("wiggle_level", 0)
                val title = widgetData.getString("wiggle_level_title", "Limace endormie 🐌")
                val streak = widgetData.getInt("wiggle_streak", 0)
                val breaks = widgetData.getInt("wiggle_breaks", 0)

                setTextViewText(R.id.widget_level, "Niveau $level")
                setTextViewText(R.id.widget_title, title)
                setTextViewText(R.id.widget_streak, "🔥 $streak j")
                setTextViewText(R.id.widget_breaks, "✅ $breaks")

                // Tap sur le widget → ouvre l'app
                val launchIntent = context.packageManager
                    .getLaunchIntentForPackage(context.packageName)
                if (launchIntent != null) {
                    val pending = PendingIntent.getActivity(
                        context,
                        0,
                        launchIntent,
                        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
                    )
                    setOnClickPendingIntent(R.id.widget_root, pending)
                }
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
