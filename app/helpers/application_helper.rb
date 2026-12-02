module ApplicationHelper
  # Player avatar: their Cloudinary photo, or the default pixel profile image.
  def avatar_for(user, css_class: "avatar")
    alt = user.nickname.presence || user.first_name
    if user.photo.attached?
      cl_image_tag user.photo.key, class: css_class, alt: alt
    else
      image_tag "profile.png", class: css_class, alt: alt
    end
  end

  # "Back" link to the page the player came from (e.g. their game list),
  # or to a sensible fallback when they arrived directly or from this same page.
  def back_link(fallback_path, fallback_label)
    referer = request.referer.to_s
    from = URI.parse(referer) rescue nil
    same_site = from&.host == request.host && from&.path != request.path
    path = same_site ? referer : fallback_path
    label = same_site ? "Back" : fallback_label

    link_to path, class: "back-link" do
      tag.i(class: "fas fa-arrow-left", "aria-hidden": true) + " #{label}"
    end
  end

  # FreeToGame sends release dates as "YYYY-MM-DD" strings.
  def release_date_for(game)
    Date.parse(game.release_date).strftime("%b %d, %Y")
  rescue ArgumentError, TypeError
    game.release_date
  end

  def stars_for(score)
    filled = score.to_f.round
    safe_join(
      Array.new(5) { |i| tag.i(class: "#{i < filled ? 'fas' : 'far'} fa-star text-warning") }
    ) + tag.span("#{score} out of 5 stars", class: "sr-only")
  end
end
