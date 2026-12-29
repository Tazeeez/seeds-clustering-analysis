# Seeds Clustering: K-means vs Hierarchical

An unsupervised learning project in R. I cluster the UCI **seeds** dataset *without* looking at the labels, then check which method rediscovers the three real wheat varieties best.

Built during my BSc Computer Science (Artificial Intelligence) at Brunel University London.

**Result in one line:** K-means with **k = 3** matched the real varieties best (Weighted Kappa **0.775**), ahead of the best hierarchical method, complete linkage (**0.744**).

---

## 1. The question
If a clustering algorithm never sees the seed varieties, can it still find them from the measurements alone? And which algorithm does it best?

## 2. The data
- **209 seeds**, each with 7 measurements: area, perimeter, compactness, length, width, asymmetry and groove length.
- A separate file holds the **true variety** of each seed (3 varieties, about 70 seeds each). It is used only at the end, to score the clusters.

## 3. What I did

### Step 1: Prepare the data
I removed missing values and **standardised** every measurement (mean 0, standard deviation 1). The seven features are on different scales, and without this the larger numbers, such as area, would dominate the distance calculations.

```r
mydata     = na.omit(mydata)
scaledData = scale(mydata)
```

### Step 2: K-means with k = 2, 3 and 5
K-means needs the number of clusters in advance, so I tried three values. The true number is 3, so k = 2 and k = 5 test what happens when the number is wrong.

```r
kfit <- kmeans(scaledData, 3)
```

Each plot shows every pair of the 7 standardised measurements, coloured by cluster.

| k = 2 | k = 3 | k = 5 |
|---|---|---|
| ![K-means k=2](figures/01_kmeans_k2_clusters.png) | ![K-means k=3](figures/02_kmeans_k3_clusters.png) | ![K-means k=5](figures/03_kmeans_k5_clusters.png) |

### Step 3: Hierarchical clustering
I built a tree of the seeds using Euclidean distance and three linkage methods, which differ in how the distance between two groups is measured. I cut each tree into **3 clusters**, shown by the red boxes or line on the dendrograms.

```r
d   <- dist(scaledData, method = "euclidean")
fit <- hclust(d, method = "average")     # also "complete" and "single"
Hgroups <- cutree(fit, k = 3)
```

| Linkage | Dendrogram | Clusters |
|---|---|---|
| Average | ![Average dendrogram](figures/04_hclust_average_dendrogram.png) | ![Average clusters](figures/05_hclust_average_clusters.png) |
| Complete | ![Complete dendrogram](figures/06_hclust_complete_dendrogram.png) | ![Complete clusters](figures/07_hclust_complete_clusters.png) |
| Single | ![Single dendrogram](figures/08_hclust_single_dendrogram.png) | ![Single clusters](figures/09_hclust_single_clusters.png) |

### Step 4: Score each result against the real varieties
Cluster numbers are arbitrary (cluster "1" might be variety "3"), so I used **Weighted Kappa**, a pair-counting score. For every pair of seeds it checks whether the clustering and the real labels agree about keeping them together or apart. It does not depend on how the clusters are numbered. A score near **0** means no better than chance, and **1** means perfect agreement.

## 4. Results

![Weighted Kappa comparison](figures/10_weighted_kappa_comparison.png)

| Method | Weighted Kappa | Notes |
|---|---|---|
| K-means, k = 2 | 0.491 | Forces three varieties into two groups |
| **K-means, k = 3** | **0.775** | **Best overall** (range 0.761 to 0.824 across starts) |
| K-means, k = 5 | 0.562 | Splits real groups apart (range 0.502 to 0.631) |
| Hierarchical, average | 0.670 | Cluster sizes 74 / 73 / 62 |
| Hierarchical, complete | 0.744 | Best hierarchical method, sizes 76 / 74 / 59 |
| Hierarchical, single | 0.000 | 205 of 209 seeds in one cluster |

K-means starts from random points, so its score changes slightly between runs. The k-means figures are the **median of 200 repeated runs**, with the range in the notes. The hierarchical methods are deterministic.

## 5. Findings
- **K-means with k = 3 matched the real varieties best** (0.775). It beat every other method in all 200 random starts, and with clusters matched to classes, about 92% of seeds land in their true variety.
- **The number of clusters matters.** Using k = 2 or k = 5 instead of the true 3 lowered the score sharply (0.491 and 0.562).
- **Complete linkage was the best hierarchical method** (0.744), close behind k-means. Average linkage was weaker (0.670).
- **Single linkage failed completely** (about 0). It chains nearby points together, so almost every seed ended up in one giant cluster, which says nothing about the varieties. The dendrogram shows this: one long chain, with a few outliers splitting off at the top.

## 6. Limitations
- Weighted Kappa needs the true labels, which exist here only because this is a benchmark dataset. On unlabelled data, the number of clusters would have to be chosen another way.
- The seven features are strongly related (for example area and perimeter), so the clusters overlap in several of the plots.
- I tested one distance measure (Euclidean) and one cut level for the hierarchical trees (3 clusters).

## 7. Design choices
- **Colour-blind friendly:** the cluster plots use the **viridis** palette, because I have colour blindness and wanted them to stay readable.
- **Not one lucky run:** k-means starts from random points, so I looked at how its score varies across many repeated runs before drawing a conclusion.

## 8. Tools
R, the `viridis` package, and base R `kmeans`, `hclust`, `dist` and `scale`.

## 9. Repository layout
```
seeds-clustering/
  README.md              this walkthrough
  seeds_clustering.R     the full analysis
  figures/               the 10 figures shown above
  data/                  notes on the input files (see data/README.md)
  R/                     notes on the Weighted Kappa function (see R/README.md)
```

The seeds data comes from the [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/236/seeds). The Weighted Kappa function was supplied with the module, so it and the course copies of the data are not included here.
