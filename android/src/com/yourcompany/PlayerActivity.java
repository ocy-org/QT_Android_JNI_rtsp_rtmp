package com.yourcompany;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.view.WindowManager;
import android.widget.FrameLayout;
import android.widget.Toast;

import androidx.media3.common.MediaItem;
import androidx.media3.common.PlaybackException;
import androidx.media3.common.Player;
import androidx.media3.exoplayer.ExoPlayer;
import androidx.media3.exoplayer.rtsp.RtspMediaSource;
import androidx.media3.ui.AspectRatioFrameLayout;
import androidx.media3.ui.PlayerView;
import androidx.media3.datasource.DefaultDataSource;
import androidx.media3.datasource.rtmp.RtmpDataSource;
import androidx.media3.exoplayer.source.ProgressiveMediaSource;

public class PlayerActivity extends Activity {

    private static ExoPlayer sPlayer;
    private PlayerView playerView;

    public static void startFromQt(Activity activity, String url) {
        android.util.Log.i("QtPlayer", "startFromQt: " + url);
        Intent i = new Intent(activity, PlayerActivity.class);
        i.putExtra("url", url);
        i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        activity.startActivity(i);
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        // ★ 1. 全屏沉浸：去掉标题栏 + 状态栏
        requestWindowFeature(Window.FEATURE_NO_TITLE);
        getWindow().setFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN,
                WindowManager.LayoutParams.FLAG_FULLSCREEN);

        FrameLayout root = new FrameLayout(this);
        root.setBackgroundColor(0xFF000000);

        playerView = new PlayerView(this);
        // ★ 2. 等比缩放适配，不留黑边（按视频比例铺满）
        playerView.setResizeMode(AspectRatioFrameLayout.RESIZE_MODE_ZOOM);
        // ★ 3. 隐藏 ExoPlayer 自带的底部控制条（更干净）
        playerView.setUseController(false);

        root.addView(playerView,
                new FrameLayout.LayoutParams(
                        ViewGroup.LayoutParams.MATCH_PARENT,
                        ViewGroup.LayoutParams.MATCH_PARENT));
        setContentView(root);

        String url = getIntent().getStringExtra("url");
        if (url == null || url.isEmpty()) {
            Toast.makeText(this, "未收到播放地址", Toast.LENGTH_SHORT).show();
            finish();
            return;
        }
        android.util.Log.i("QtPlayer", "Playing URL: " + url);

        sPlayer = new ExoPlayer.Builder(this).build();
        playerView.setPlayer(sPlayer);

        if (url.startsWith("rtsp://")) {
            RtspMediaSource source = new RtspMediaSource.Factory()
                    .createMediaSource(MediaItem.fromUri(url));
            sPlayer.setMediaSource(source);
        } else if (url.startsWith("rtmp://")) {
            // ★ 新增分支：RTMP 走 RtmpDataSource
            MediaItem item = MediaItem.fromUri(url);
            DefaultDataSource.Factory factory =
                    new DefaultDataSource.Factory(this,
                            new RtmpDataSource.Factory());
            ProgressiveMediaSource source =
                    new ProgressiveMediaSource.Factory(factory)
                            .createMediaSource(item);
            sPlayer.setMediaSource(source);
        } else {
            sPlayer.setMediaItem(MediaItem.fromUri(url));
        }

        sPlayer.addListener(new Player.Listener() {
            @Override
            public void onPlaybackStateChanged(int state) {
                String s;
                if (state == Player.STATE_READY)
                    s = "✅ 连接成功，正在播放";
                else if (state == Player.STATE_BUFFERING)
                    s = "⏳ 缓冲中...";
                else if (state == Player.STATE_IDLE)
                    s = "待机";
                else
                    s = "播放结束";
                android.util.Log.i("QtPlayer", "state: " + s);
                QtBridge.playerStatusChanged(s);
            }

            @Override
            public void onPlayerError(PlaybackException error) {
                String msg = "❌ 播放失败: " + error.getMessage();
                android.util.Log.e("QtPlayer", msg, error);
                QtBridge.playerStatusChanged(msg);
                Toast.makeText(PlayerActivity.this, msg, Toast.LENGTH_LONG).show();
            }
        });

        sPlayer.prepare();
        sPlayer.setPlayWhenReady(true);
    }

    @Override
    protected void onDestroy() {
        releasePlayer();
        super.onDestroy();
    }

    @SuppressWarnings("deprecation")
    @Override
    public void onBackPressed() {
        releasePlayer();
        finish();
    }

    public static void releasePlayer() {
        if (sPlayer != null) {
            sPlayer.release();
            sPlayer = null;
            android.util.Log.i("QtPlayer", "player released");
        }
    }
}
