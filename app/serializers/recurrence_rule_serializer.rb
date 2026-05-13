class RecurrenceRuleSerializer
  include JSONAPI::Serializer

  attributes :kind, :interval, :day_of_month, :dates, :parity, :starts_on, :ends_on
end
