/**
 * Persists PricingCalculator DTOs as standard QuoteLineItems.
 * Deployable without the CPQ managed package. In a CPQ org, map the
 * same DTOs to SBQQ__QuoteLine__c — PricingCalculator does not change.
 * Caller supplies a PricebookEntry Id per line description (synthetic in tests).
 */
public with sharing class QuoteLineWriter {

    public class WriterException extends Exception {}

    public static List<QuoteLineItem> writeLines(
        Id quoteId,
        List<PricingCalculator.LineDTO> lines,
        Map<String, Id> pricebookEntryByDescription
    ) {
        if (quoteId == null) throw new WriterException('quoteId is required.');
        if (lines == null || lines.isEmpty()) return new List<QuoteLineItem>();
        List<QuoteLineItem> records = new List<QuoteLineItem>();
        for (PricingCalculator.LineDTO dto : lines) {
            Id pbeId = pricebookEntryByDescription == null ? null
                : pricebookEntryByDescription.get(dto.description);
            if (pbeId == null) {
                throw new WriterException('Missing PricebookEntry for line: ' + dto.description);
            }
            records.add(new QuoteLineItem(
                QuoteId = quoteId,
                PricebookEntryId = pbeId,
                Quantity = dto.quantity,
                UnitPrice = dto.unitPrice,
                Description = dto.description
            ));
        }
        insert records;
        return records;
    }
}
