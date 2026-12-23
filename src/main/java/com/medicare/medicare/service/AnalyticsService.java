package com.medicare.medicare.service;

import com.medicare.medicare.dao.ConsultationRepository;
import com.medicare.medicare.model.Consultation;
import com.medicare.medicare.model.Statut;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.*;

/**
 * Aggregates consultation time-series and status metrics for dashboard charts.
 */
@Service
public class AnalyticsService {

    private static final DateTimeFormatter MONTH_LABEL_FMT =
            DateTimeFormatter.ofPattern("MMM yyyy", Locale.FRENCH);

    private final ConsultationRepository consultations;

    public AnalyticsService(ConsultationRepository consultations) {
        this.consultations = consultations;
    }

    public Map<String, Object> buildConsultationCurve(Long medecinId) {
        YearMonth current = YearMonth.now();
        List<YearMonth> months = new ArrayList<>();
        for (int i = 5; i >= 0; i--) {
            months.add(current.minusMonths(i));
        }

        LocalDate start = months.get(0).atDay(1);
        List<Consultation> list = (medecinId == null)
                ? consultations.findByDateConsultationGreaterThanEqualOrderByDateConsultationAsc(start)
                : consultations.findByMedecinIdOrderByDateConsultationDescHeureDesc(medecinId);

        Map<YearMonth, long[]> buckets = new LinkedHashMap<>();
        for (YearMonth ym : months) {
            buckets.put(ym, new long[4]); // [total, demandee, programmee, effectuee]
        }

        for (Consultation c : list) {
            if (c.getDateConsultation() == null) {
                continue;
            }
            YearMonth ym = YearMonth.from(c.getDateConsultation());
            long[] counts = buckets.get(ym);
            if (counts == null) {
                continue;
            }
            counts[0]++;
            if (c.getStatut() == Statut.DEMANDEE) counts[1]++;
            else if (c.getStatut() == Statut.PROGRAMMEE) counts[2]++;
            else if (c.getStatut() == Statut.EFFECTUEE) counts[3]++;
        }

        List<String> labels = new ArrayList<>();
        List<Long> totalSeries = new ArrayList<>();
        List<Long> demandeeSeries = new ArrayList<>();
        List<Long> programmeeSeries = new ArrayList<>();
        List<Long> effectueeSeries = new ArrayList<>();

        for (Map.Entry<YearMonth, long[]> entry : buckets.entrySet()) {
            labels.add(entry.getKey().format(MONTH_LABEL_FMT));
            long[] vals = entry.getValue();
            totalSeries.add(vals[0]);
            demandeeSeries.add(vals[1]);
            programmeeSeries.add(vals[2]);
            effectueeSeries.add(vals[3]);
        }

        Map<String, Object> result = new HashMap<>();
        result.put("labelsJson", toJsonStringArray(labels));
        result.put("totalJson", toJsonNumberArray(totalSeries));
        result.put("demandeeJson", toJsonNumberArray(demandeeSeries));
        result.put("programmeeJson", toJsonNumberArray(programmeeSeries));
        result.put("effectueeJson", toJsonNumberArray(effectueeSeries));
        return result;
    }

    private String toJsonStringArray(List<String> values) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < values.size(); i++) {
            if (i > 0) sb.append(',');
            String escaped = values.get(i).replace("\\", "\\\\").replace("\"", "\\\"");
            sb.append('"').append(escaped).append('"');
        }
        return sb.append(']').toString();
    }

    private String toJsonNumberArray(List<Long> values) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < values.size(); i++) {
            if (i > 0) sb.append(',');
            sb.append(values.get(i));
        }
        return sb.append(']').toString();
    }
}
