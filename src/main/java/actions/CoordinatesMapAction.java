package actions;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;

import org.apache.struts2.ServletActionContext;

import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import com.opensymphony.xwork2.ActionSupport;

import jakarta.servlet.http.HttpServletResponse;

public class CoordinatesMapAction extends ActionSupport {

	private static final String NO_RESULT = "{\"lat\": -1, \"lon\": -1}";

	private String adresse;
	private String coordinates;

	public String execute() {
        HttpURLConnection conn = null;
        try {
            if (adresse == null || adresse.isBlank()) {
            	coordinates = NO_RESULT;
            } else {
	            String encodedAddress = java.net.URLEncoder.encode(adresse, "UTF-8");
	            String apiUrl = "https://nominatim.openstreetmap.org/search?format=json&limit=1&q=" + encodedAddress;
	            URL url = new URL(apiUrl);
	            conn = (HttpURLConnection) url.openConnection();
	            conn.setRequestMethod("GET");
	            // Nominatim exige un User-Agent identifiable, sinon il repond 403
	            conn.setRequestProperty("User-Agent", "DPexplorer/1.0 (projet universitaire)");
	            conn.setConnectTimeout(5000);
	            conn.setReadTimeout(5000);

	            StringBuilder sb = new StringBuilder();
	            try (BufferedReader reader = new BufferedReader(new InputStreamReader(conn.getInputStream()))) {
	            	String line;
	            	while ((line = reader.readLine()) != null) {
	            		sb.append(line);
	            	}
	            }
	            coordinates = extractCoordinates(sb.toString());
            }
        } catch (Exception e) {
        	coordinates = NO_RESULT;
        } finally {
        	if (conn != null) {
            	conn.disconnect();
            }
        }
        HttpServletResponse httpResponse = ServletActionContext.getResponse();
        httpResponse.setContentType("application/json");
        try {
            httpResponse.getWriter().write(coordinates);
        } catch (IOException e) {
            return "";
        }
        return null;
    }

	private String extractCoordinates(String json) {
        try {
            JsonElement parsed = new JsonParser().parse(json);
            if (!parsed.isJsonArray()) {
            	return NO_RESULT;
            }
            JsonArray results = parsed.getAsJsonArray();
            if (results.size() == 0) {
            	return NO_RESULT;
            }
            JsonObject first = results.get(0).getAsJsonObject();
            if (!first.has("lat") || !first.has("lon")) {
            	return NO_RESULT;
            }
            String lat = first.get("lat").getAsString();
            String lon = first.get("lon").getAsString();
            return "{\"lat\": " + lat + ", \"lon\": " + lon + "}";
        } catch (Exception e) {
            return NO_RESULT;
        }
    }

    public String getCoordinates() {
        return coordinates;
    }
    public String getAdresse() {
        return adresse;
    }
    public void setAdresse(String adresse) {
        this.adresse= adresse;
    }
}
