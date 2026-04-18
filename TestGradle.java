import java.net.*;
import java.io.*;

public class TestGradle {
    public static void main(String[] args) throws Exception {
        System.setProperty("http.proxyHost", "");
        System.setProperty("http.proxyPort", "");
        System.setProperty("https.proxyHost", "");
        System.setProperty("https.proxyPort", "");
        System.setProperty("java.net.useSystemProxies", "false");

        System.setProperty("http.proxyHost", "127.0.0.1");
        System.setProperty("http.proxyPort", "7890");
        System.setProperty("https.proxyHost", "127.0.0.1");
        System.setProperty("https.proxyPort", "7890");

        System.out.println("Testing services.gradle.org via proxy 127.0.0.1:7890...");
        try {
            URL url = new URL("https://services.gradle.org/distributions/gradle-8.14-bin.zip");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setConnectTimeout(5000);
            conn.setReadTimeout(10000);
            conn.setRequestProperty("User-Agent", "Mozilla/5.0");
            int code = conn.getResponseCode();
            System.out.println("Response code: " + code);
            System.out.println("Content-Length: " + conn.getHeaderField("Content-Length"));
            conn.disconnect();
        } catch (Exception e) {
            System.out.println("FAILED: " + e.getMessage());
            e.printStackTrace();
        }

        System.out.println("\nTesting dl.google.com via proxy...");
        try {
            URL url2 = new URL("https://dl.google.com/android/repository/repository2-3.xml");
            HttpURLConnection conn2 = (HttpURLConnection) url2.openConnection();
            conn2.setConnectTimeout(5000);
            conn2.setRequestProperty("User-Agent", "Mozilla/5.0");
            int code2 = conn2.getResponseCode();
            System.out.println("Response code: " + code2);
            conn2.disconnect();
        } catch (Exception e) {
            System.out.println("FAILED: " + e.getMessage());
        }
    }
}
