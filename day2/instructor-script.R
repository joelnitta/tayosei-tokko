# =============================================================================
# 多様性生物学特講1 第2回「再現可能なデータ解析実践」
# 講師用ライブコーディング台本 (2026-12-10, 12:50–18:00)
#
# - スライド (slides.qmd) と同じ順番・同じ見出し
# - 「# >>> コミット」はここで受講生と一緒に Git コミットする合図
# - 時間の目安を各セクションの見出しに記載
# - 受講生のプロジェクトでは、このファイルの内容を analysis.R に少しずつ打ち込む
#   （基本は一緒にタイプする。データフレーム作成など長いコードはコピペ OK）
# =============================================================================


# 1. R と RStudio (13:00–13:35) -----------------------------------------------

# コンソールは電卓
3 + 5
12 / 7

# 「オブジェクト」に値を入れる (<- は「代入」)
n_species <- 674
n_species
n_species * 2

# ベクトル: 同じ型の値の並び
genera <- c("Hymenophyllum", "Crepidomanes", "Vandenboschia")
length(genera)
genera[2]

# 関数: 名前(引数)
round(3.14159, digits = 2)
mean(c(10, 20, 30))

# ヘルプ
?round

# パッケージを読み込む (インストールは事前準備で済み)
library(tidyverse)

# データフレーム: 表形式のデータ
sample_df <- tibble(
  species = c("sp_A", "sp_B", "sp_C"),
  lat     = c(34.5, 33.0, 36.1),
  long    = c(130.1, 140.2, 135.3)
)
sample_df
nrow(sample_df)
sample_df$lat

# 課題1: genera に "Abrodictyum" を加えた新しいベクトルを作り、長さを確認しよう
# 解答例:
genera2 <- c(genera, "Abrodictyum")
length(genera2)


# 2. プロジェクトと Git (13:35–14:05) ------------------------------------------
# ここは主に RStudio の画面操作。コンソールで以下を実行する。

# (1) File > New Project > New Directory > New Project
#     ディレクトリ名: fern-analysis
# (2) Git の初期設定 (一度だけ。名前とメールは各自のもの)
# usethis::use_git_config(user.name = "Taro Chiba", user.email = "taro@example.com")
# (3) プロジェクトを Git で管理する → RStudio が再起動する
# usethis::use_git()
# (4) フォルダを作る
# dir.create("data_raw")   # 生データ (編集しない！)
# dir.create("results")    # 図や表 (コードからいつでも再生成できる)
# (5) File > New File > R Script → analysis.R として保存
# (6) .gitignore に .Renviron を追加 (API キーなどの「秘密」を Git に入れない)
# usethis::use_git_ignore(".Renviron")
# >>> コミット: 「プロジェクトを作成」 (Git ペイン → Commit)


# 3. GBIF からデータを取得 (14:05–14:20) ----------------------------------------

library(tidyverse)
library(rgbif)

# 日本産コケシノブ科 (Hymenophyllaceae) の標本データを取得
# - 1日目に見た「標本庫の標本」と同じ種類のデータ
# - 1980 年以降に採集された標本に絞る (古い標本は座標があいまいなことが多い。
#   また、occ_data() で取れるのは 1 万件まで)
# - 約 8,300 件。30 秒〜1 分ほどかかる
ferns_gbif <- occ_data(
  scientificName = "Hymenophyllaceae",
  country        = "JP",
  hasCoordinate  = TRUE,
  basisOfRecord  = "PRESERVED_SPECIMEN",
  year           = "1980,2026",
  limit          = 10000
)

# 結果はリスト。データ本体は $data に入っている
ferns_gbif$meta$count     # GBIF 上の件数
ferns_raw <- ferns_gbif$data
dim(ferns_raw)            # 行数 × 列数 (列が 100 以上ある！)

# 必要な列だけ残して、生データとして保存
ferns_raw <- ferns_raw |>
  select(
    key, species, scientificName, taxonRank,
    decimalLatitude, decimalLongitude, coordinateUncertaintyInMeters,
    year, institutionCode, catalogNumber
  )

write_csv(ferns_raw, "data_raw/hymenophyllaceae_gbif.csv")

# --- Wi-Fi が使えない・時間がかかりすぎる場合 ---
# 講師が用意した同じデータ (Moodle で配布) を data_raw/ に置いて読み込む
ferns_raw <- read_csv("data_raw/hymenophyllaceae_gbif.csv")

# >>> コミット: 「GBIF から生データを取得」


# 4. データの整理 (14:30–15:05) ------------------------------------------------

ferns_raw <- read_csv("data_raw/hymenophyllaceae_gbif.csv")

# データを眺める
glimpse(ferns_raw)

# select(): 列を選ぶ。ついでに名前を短くする
ferns_raw |>
  select(species, lat = decimalLatitude, long = decimalLongitude)

# filter(): 行を選ぶ
ferns_raw |>
  filter(year >= 2020)

# 種まで同定されていない記録は？
ferns_raw |>
  filter(is.na(species))

# taxonRank の内訳を数える
ferns_raw |>
  count(taxonRank)

# パイプ |> で処理をつなげる
ferns <- ferns_raw |>
  filter(!is.na(species)) |>                       # 種名がある
  filter(is.na(coordinateUncertaintyInMeters) |
           coordinateUncertaintyInMeters <= 10000) |> # 座標の誤差が 10km 以下
  select(species, lat = decimalLatitude, long = decimalLongitude) |>
  distinct()                                        # 重複を除く

ferns

# 種数
ferns |>
  distinct(species) |>
  nrow()

# 課題2: 記録数が最も多い種は？ 上位 5 種を表示しよう
# ヒント: count(), arrange(), desc(), head()
# 解答例:
ferns |>
  count(species) |>
  arrange(desc(n)) |>
  head(5)
# (count(species, sort = TRUE) でも OK)

# >>> コミット: 「データの整理」


# 5. 種数の地図 (15:05–15:40) --------------------------------------------------

# 緯度経度を 0.2 度 (約 20km) のグリッドにまとめる (1日目スライドの「有無マトリックス」)
grid_size <- 0.2

ferns_grid <- ferns |>
  mutate(
    lat_cell  = floor(lat / grid_size) * grid_size + grid_size / 2,
    long_cell = floor(long / grid_size) * grid_size + grid_size / 2
  ) |>
  distinct(species, lat_cell, long_cell)

ferns_grid

# 有無マトリックス (行 = 地点, 列 = 種) も作れる
comm_matrix <- ferns_grid |>
  mutate(present = 1) |>
  pivot_wider(names_from = species, values_from = present, values_fill = 0)

dim(comm_matrix)
comm_matrix[1:5, 1:6]

# 地点ごとの種数
richness <- ferns_grid |>
  count(lat_cell, long_cell, name = "richness")

richness |>
  arrange(desc(richness))

# 日本の輪郭
library(sf)
japan <- rnaturalearth::ne_countries(
  country = "Japan", scale = "medium", returnclass = "sf"
)

# 地図を描く
richness_map <- ggplot() +
  geom_sf(data = japan, fill = "grey90", color = "grey60") +
  geom_tile(
    data = richness,
    aes(x = long_cell, y = lat_cell, fill = richness)
  ) +
  scale_fill_viridis_c() +
  labs(x = NULL, y = NULL, fill = "Richness") +
  theme_bw()

richness_map

# 図を保存する (results/ はコードから再生成できるもの)
ggsave("results/richness_map.png", richness_map, width = 6, height = 6)

# 課題3: grid_size を 0.5 に変えて、地図を描き直そう。何が変わる？

# >>> コミット: 「種数の地図」


# 6. AI と一緒にコーディング (15:40–16:00) --------------------------------------
# Posit Assistant (RStudio 内の AI エージェント) を使う
#
# 講師デモ用プロンプト (Plan モードで):
#   「analysis.R の richness_map のコードを参考に、
#     緯度 (lat_cell) ごとの平均種数を折れ線グラフにしてください。
#     図は results/richness_by_lat.png に保存してください。」
#   → 計画を確認 → 承認 → 実行結果と Git ペインの差分を一緒に確認
#
# わざと失敗させるデモ:
#   「ferns データの elevation 列を使って、標高ごとの種数を図にして」
#   → elevation 列は select() で落としたので存在しない。
#     AI がどう対応するか (エラーを読む・存在しない列をでっちあげる) を観察し、
#     「実行して確かめる」「データを知っているのは自分」を強調。
#
# 受講生の課題 (10 分):
#   次のどれかを AI に頼んで、実行・確認・コミットする
#   - 地図の色を変える / タイトルを付ける
#   - 記録数の多い上位 10 種の棒グラフを作る
#   - 自分のコードの一部を選んで「説明して」と頼む


# 7. 系統樹と系統的多様性 (16:10–16:50) -----------------------------------------

library(ape)
library(ftolr)

# FTOL (1日目に紹介した全シダ類系統樹) を読み込む
fern_tree <- ft_tree(drop_og = TRUE)
fern_tree
Ntip(fern_tree)

# GBIF の種名は "Genus species"、系統樹は "Genus_species"
head(fern_tree$tip.label)

ferns_grid <- ferns_grid |>
  mutate(species_tree = str_replace(species, " ", "_"))

# 系統樹に入っている種・入っていない種
species_list <- ferns_grid |>
  distinct(species_tree) |>
  mutate(in_tree = species_tree %in% fern_tree$tip.label)

species_list |>
  count(in_tree)

species_list |>
  filter(!in_tree)
# → 分類体系 (学名) の違い、未解析の種など。実際の研究ではここに一番時間がかかる

# コケシノブ科の系統樹を切り出す
hymeno_tree <- keep.tip(
  fern_tree,
  species_list |> filter(in_tree) |> pull(species_tree)
)
plot(hymeno_tree, cex = 0.6)

# 系統的多様性 (PD) を計算する関数を自分で書く
# PD = 群集の種をつなぐ枝の長さの合計 (Faith 1992)
calc_pd <- function(species, tree) {
  sub_tree <- keep.tip(tree, species)
  sum(sub_tree$edge.length)
}

# 試してみる
calc_pd(c("Hymenophyllum_barbatum", "Crepidomanes_parvulum"), hymeno_tree)

# 地点ごとに PD を計算 (2種以上の地点のみ)
pd_by_cell <- ferns_grid |>
  filter(species_tree %in% hymeno_tree$tip.label) |>
  group_by(lat_cell, long_cell) |>
  filter(n() >= 2) |>
  summarize(
    richness = n(),
    pd       = calc_pd(species_tree, hymeno_tree),
    .groups  = "drop"
  )

pd_by_cell

# 課題4 (AI 使用可): 種数と PD の散布図を描こう (1日目スライド「PD は種数と相関している」)
# 解答例:
pd_richness_plot <- ggplot(pd_by_cell, aes(x = richness, y = pd)) +
  geom_point(alpha = 0.5) +
  geom_smooth() +
  labs(x = "Species richness", y = "Phylogenetic diversity (PD)") +
  theme_bw()

pd_richness_plot
ggsave("results/pd_richness.png", pd_richness_plot, width = 5, height = 4)

# 課題5 (AI 使用可): PD の地図を描こう
# 解答例:
pd_map <- ggplot() +
  geom_sf(data = japan, fill = "grey90", color = "grey60") +
  geom_tile(data = pd_by_cell, aes(x = long_cell, y = lat_cell, fill = pd)) +
  scale_fill_viridis_c() +
  labs(x = NULL, y = NULL, fill = "PD") +
  theme_bw()

pd_map
ggsave("results/pd_map.png", pd_map, width = 6, height = 6)

# >>> コミット: 「系統的多様性」


# 8. GitHub で共有 (16:50–17:15) -----------------------------------------------

# (1) 再現性チェック: Session > Restart R → analysis.R を上から全部実行 (Ctrl/Cmd + Shift + Enter)
#     エラーなく最後まで動けば OK
#     (GBIF のダウンロード部分はコメントアウトして、保存した CSV を読む形にしておく)

# (2) README.md を作る (約 8 分)
#     スライド「README ＝ 表紙」→「Markdown：生のテキストと表示結果」→「Markdown の書き方」
#     usethis::use_readme_md() で README.md を開き、見出し・箇条書き・太字を使って書く
#     * RStudio では「生のテキスト」しか見えない。表示結果は GitHub で確認する (下の (5))
#     * 課題ページの README の節からスライドへリンクしている (#markdown-cheatsheet)
# usethis::use_readme_md()

# (3) GitHub のトークンを作って登録 (一度だけ)
# usethis::create_github_token()   # ブラウザが開く → Generate token → コピー
# gitcreds::gitcreds_set()          # コピーしたトークンを貼り付け

# (4) GitHub にリポジトリを作って push
# usethis::use_github()            # ブラウザでリポジトリが開く

# (5) GitHub で README を見る
#     リポジトリ → README.md → 「Preview」と「Code」を切り替えて、生のテキストと表示結果を見比べる
#     (GitHub 上では直さない。直すときは RStudio で編集 → コミット → Push)

# 実行環境の記録
sessionInfo()

# >>> コミット & プッシュ: 「README を追加」 → Push ボタン


# 9. 課題の説明とまとめ (17:15–17:40, 〜18:00 予備) ------------------------------
# assignment.html を参照
