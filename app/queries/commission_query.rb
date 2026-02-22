# Calculates quarterly commission for a single user in a given year.
#
# Direct commission:   5% of sales the user created themselves.
# Indirect commission: 2% of sales by other users on contacts where
#                      this user is the primary_user.
#
# Returns an array of 4 OpenStructs (one per quarter), always including
# quarters with zero sales so the report table is always complete.
class CommissionQuery
  DIRECT_RATE   = 0.05
  INDIRECT_RATE = 0.02

  Row = Struct.new(:quarter, :direct_sales, :indirect_sales, :commission, keyword_init: true)

  def initialize(user:, year:)
    @user = user
    @year = year
  end

  def rows
    indexed = run_query.index_by { |r| r["quarter"].to_i }
    (1..4).map do |q|
      r = indexed[q]
      direct   = r ? r["direct_sales"].to_d   : 0
      indirect = r ? r["indirect_sales"].to_d : 0
      Row.new(
        quarter:        q,
        direct_sales:   direct,
        indirect_sales: indirect,
        commission:     (direct * DIRECT_RATE) + (indirect * INDIRECT_RATE)
      )
    end
  end

  def totals
    rows.then do |rs|
      Row.new(
        quarter:        nil,
        direct_sales:   rs.sum(&:direct_sales),
        indirect_sales: rs.sum(&:indirect_sales),
        commission:     rs.sum(&:commission)
      )
    end
  end

  private

  def run_query
    uid = @user.id

    Sale.joins(:contact)
        .where(
          "EXTRACT(YEAR FROM sold_on) = ? AND (sales.user_id = ? OR contacts.primary_user_id = ?)",
          @year, uid, uid
        )
        .group(Arel.sql("EXTRACT(QUARTER FROM sold_on)::int"))
        .order(Arel.sql("EXTRACT(QUARTER FROM sold_on)::int"))
        .pluck(
          Arel.sql("EXTRACT(QUARTER FROM sold_on)::int AS quarter"),
          Arel.sql("SUM(CASE WHEN sales.user_id = #{uid} THEN amount ELSE 0 END) AS direct_sales"),
          Arel.sql("SUM(CASE WHEN sales.user_id != #{uid} AND contacts.primary_user_id = #{uid} THEN amount ELSE 0 END) AS indirect_sales")
        )
        .map { |q, d, i| { "quarter" => q, "direct_sales" => d, "indirect_sales" => i } }
  end
end
