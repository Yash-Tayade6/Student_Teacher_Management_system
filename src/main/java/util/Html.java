package util;

public final class Html {
    private Html() {}

    /** Escapes text so it is safe to print inside HTML. */
    public static String esc(Object o) {
        if (o == null) return "";
        return String.valueOf(o).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
}
