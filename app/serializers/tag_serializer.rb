class TagSerializer
  include JSONAPI::Serializer

  attributes :name, :protected
end
