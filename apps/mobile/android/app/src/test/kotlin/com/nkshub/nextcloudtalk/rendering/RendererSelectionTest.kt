package com.nkshub.nextcloudtalk.rendering

import android.content.pm.PackageManager
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
class RendererSelectionTest {
    /** Reads the flag the way FlutterLoader does, from the merged manifest. */
    private fun impellerFlag(): Any? {
        val context = RuntimeEnvironment.getApplication()
        val metaData = context.packageManager
            .getApplicationInfo(context.packageName, PackageManager.GET_META_DATA)
            .metaData
        @Suppress("DEPRECATION")
        return metaData.get("io.flutter.embedding.android.EnableImpeller")
    }

    @Test
    @Config(sdk = [29])
    fun androidTenFallsBackToSkia() {
        assertEquals(false, impellerFlag())
    }

    @Test
    @Config(sdk = [30, 35])
    fun newerAndroidKeepsImpeller() {
        assertEquals(true, impellerFlag())
    }
}
