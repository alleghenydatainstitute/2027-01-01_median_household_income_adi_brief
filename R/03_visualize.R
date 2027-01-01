# Allegheny Data Institute
# Median household income visualization

library(ggplot2)
library(dplyr)
library(readr)
library(scales)
library(patchwork)
library(magick)

income <- read_csv(
  "data/processed/household_income_chart_data.csv",
  show_col_types = FALSE
)

adi_red <- "#B91C1C"

plot_data <- income |>
  filter(group_code %in% c("A", "B", "G", "I")) |>
  mutate(
    group = recode(
      group_code,
      A = "White",
      B = "Black",
      G = "Two or more races",
      I = "Hispanic or Latino"
    )
  )

# Labels for the end of each line
end_labels <- plot_data |>
  filter(period_end == 2024) |>
  mutate(
    label = paste0(
      group,
      " ",
      dollar(adjusted_estimate, accuracy = 1)
    )
  )

chart <- ggplot(
  plot_data,
  aes(period_end, adjusted_estimate, color = group)
) +
  geom_errorbar(
    aes(ymin = lower90, ymax = upper90),
    width = 0.3,
    linewidth = 0.5,
    alpha = 0.65
  ) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3) +
  geom_text(
    data = end_labels,
    aes(label = label),
    nudge_x = 0.6,
    hjust = 0,
    size = 3.5,
    fontface = "bold",
    show.legend = FALSE
  ) +
  scale_color_manual(
    values = c(
      "White" = "#222222",
      "Black" = adi_red,
      "Two or more races" = "#4E7185",
      "Hispanic or Latino" = "#747474"
    )
  ) +
  scale_x_continuous(
    breaks = c(2009, 2014, 2019, 2024)
  ) +
  scale_y_continuous(
    limits = c(0, 100000),
    breaks = seq(0, 100000, 20000),
    labels = label_dollar(
      scale = 0.001,
      suffix = "k"
    )
  ) +
  coord_cartesian(
    xlim = c(2008.5, 2024.5),
    clip = "off"
  ) +
  labs(
    title = "The White–Black household income gap widened",
    subtitle = paste0(
      "The gap grew from $38,049 to $44,143\n",
      "Allegheny County | Selected racial and ethnic groups | 2024 dollars"
    ),
    x = NULL,
    y = NULL,
    caption = paste0(
      "Error bars represent 90% margins of error. ",
      "Hispanic ethnicity may overlap with racial groups.\n",
      "Years represent ACS five-year period endpoints.\n",
      "Source: ADI database; U.S. Census Bureau ACS; BLS R-CPI-U-RS."
    )
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    plot.title = element_text(size = 20, face = "bold"),
    plot.subtitle = element_text(size = 12),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    plot.caption = element_text(hjust = 0, size = 9),
    plot.margin = margin(15, 180, 10, 15),
    plot.background = element_rect(
      fill = "white",
      color = NA
    )
  )

# Save high-resolution chart
temp_chart <- tempfile(fileext = ".png")

ggsave(
  filename = temp_chart,
  plot = chart,
  width = 12,
  height = 6.5,
  dpi = 300,
  bg = "white"
)

# Add ADI wordmark to a footer
img <- image_read(temp_chart)

logo <- image_read("assets/adi_wordmark.png") |>
  image_trim() |>
  image_resize("450x")

img_info <- image_info(img)
footer_height <- image_info(logo)$height + 40

img <- image_extent(
  img,
  geometry = paste0(
    img_info$width,
    "x",
    img_info$height + footer_height
  ),
  gravity = "north",
  color = "white"
)

img <- image_composite(
  img,
  logo,
  gravity = "southeast",
  offset = "+60+20"
)

image_write(
  img,
  path = "outputs/adi_median_household_income.png"
)

unlink(temp_chart)

print(chart)
