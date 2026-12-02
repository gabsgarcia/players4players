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
