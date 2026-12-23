class TagsController < ApplicationController

  def show
    @tag = Tag.find_by(name: params[:id])
    return not_found if @tag.nil?
    if params[:plus_tags]
      @additional_tags = Tag.where(name: params[:plus_tags])
    end

    if @additional_tags.present?
      common_tag_day_ids = (@additional_tags.to_a + [@tag]).map do |tag|
        tag.self_and_descendants.map(&:day_ids).flatten.uniq
      end.inject(:&)&.flatten
      @days = Day.where(id: common_tag_day_ids)
    else
      @days = Day.joins(:taggings).where(taggings: { tag:  @tag.self_and_descendants})
    end

    @days = @days.published.recent.distinct.paginate(page: params[:page])

    @tag_options = Tag.all.order(name: :asc)
  end

  def people
    people_tag = Tag.find_by_name('people')
    # order(name: :asc) doesn't work for some reason
    @people = people_tag.descendants.includes(:photos).sort_by(&:name)
    @featured_photos_by_tag_id = Hash.new { |h, k| h[k] = [] }
    featured_taggings = Tagging.where(tag: @people, featured: true).includes(:photo)
    featured_taggings.each do |tagging|
      @featured_photos_by_tag_id[tagging.tag_id] << tagging.photo
    end
  end

  def index
    @tags_and_photos = []

    tags = Tag.featured.order(name: :asc)
    tags.each do |tag|
      tag_ids = tag.self_and_descendants.pluck(:id)
      day_ids = Day.joins(:taggings).where(taggings: { tag_id: tag_ids })
      photo = Photo.where(day_id: day_ids, is_canonical: true).last
      @tags_and_photos << [tag, photo]
    end
    render 'featured'
  end

  def categories
    @categories = LegacyTag.categories.includes(:photos).sort_by { |tag| tag.name }
  end
end
