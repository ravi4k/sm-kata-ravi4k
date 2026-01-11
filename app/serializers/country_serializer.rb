class CountrySerializer < ActiveModel::Serializer
  attributes :id, :code, :name, :tds_rate

  def tds_rate
    object.tds_rate.to_s
  end
end
