pragma Singleton
import Quickshell

Singleton {
    function withOpacity(hex, opacity) {
        return hex.replace("#", "#" + Math.round(opacity * 255).toString(16).padStart(2, '0'));
    }
}
