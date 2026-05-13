Tag::PROTECTED_NAMES.each do |name|
  Tag.find_or_create_by!(name:) do |tag|
    tag.protected = true
  end
end
