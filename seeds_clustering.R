# for my colorblindness :D
install.packages("viridis")
library(viridis)

#reading files
mydata = read.csv('C:/Final Year Modules/Artificial Int_2/seeds_dataset.csv', sep=",")
source("C:/Final Year Modules/Artificial Int_2/WK_R.r")
seeds_real = read.csv('C:/Final Year Modules/Artificial Int_2/seeds_real.csv', sep=",")

#standardization and deleting missing values
mydata = na.omit(mydata)
scaledData = scale(mydata)

# K-means
wk_values_K = c()

# K = 2
  kfit <- kmeans(scaledData, 2)
  kgroups = kfit$cluster
  weightedKappa = WK_R(kfit$cluster, seeds_real$Real)
  print(paste("K-means k =", 2, "| Weighted Kappa =", round(weightedKappa, 3)))
  plot(scaledData, col=viridis(2)[kgroups], pch=16)
  wk_values_K = c(wk_values_K, round(weightedKappa, 3))

# K = 3

  kfit <- kmeans(scaledData, 3)
  kgroups = kfit$cluster
  weightedKappa = WK_R(kfit$cluster, seeds_real$Real)
  print(paste("K-means k =", 3, "| Weighted Kappa =", round(weightedKappa, 3)))
  plot(scaledData, col=viridis(3)[kgroups], pch=16)
  wk_values_K = c(wk_values_K, round(weightedKappa, 3))

# K = 5
  kfit <- kmeans(scaledData, 5)
  kgroups = kfit$cluster
  weightedKappa = WK_R(kfit$cluster, seeds_real$Real)
  print(paste("K-means k =", 5, "| Weighted Kappa =", round(weightedKappa, 3)))
  plot(scaledData, col=viridis(5)[kgroups], pch=16)
  wk_values_K = c(wk_values_K, round(weightedKappa, 3))



# wk for all hcs
wk_values_HC = c()

# Hierarchical Average
d <- dist(scaledData, method="euclidean")
fit <- hclust(d, method="average")
plot(fit)
Hgroups <- cutree(fit, k=3)
rect.hclust(fit, k=3, border="red")
wk_avg = WK_R(Hgroups, seeds_real$Real)
wk_values_HC = c(wk_values_HC, round(wk_avg, 3))
plot(scaledData, col=viridis(5)[Hgroups], pch=16)

# Hierarchical Complete
fit <- hclust(d, method="complete")
plot(fit)
Hgroups <- cutree(fit, k=3)
rect.hclust(fit, k=3, border="red")
wk_complete = WK_R(Hgroups, seeds_real$Real)
wk_values_HC = c(wk_values_HC, round(wk_complete, 3))
plot(scaledData, col=viridis(3)[Hgroups], pch=16)


# Hierarchical Single
fit <- hclust(d, method="single")
plot(fit)
Hgroups <- cutree(fit, k=3)
rect.hclust(fit, k=3, border="red")
wk_single = WK_R(Hgroups, seeds_real$Real)
wk_values_HC = c(wk_values_HC, round(wk_single, 3))
plot(scaledData, col=viridis(3)[Hgroups], pch=16)




# adding all the wk values together
all_wk = c(round(wk_values_K, 3), wk_values_HC)
all_labels = c("km k=2","km k=3","km k=5",
               "HC Avg","HC Com","HC sing")
#  bar chart
barplot(all_wk,
        names.arg=all_labels,
        xlab="Method",
        ylab="Weighted Kappa",
        main="K-means vs Hierarchical Weighted Kappa",
        ylim=c(0,1),
        las=2,
        col=c(rep("blue",3), rep("green",3)))



#  as from the bar chart, we can see the km=3 has the highest wp so that means km=3 produces the best clusters.
