cat("Rows before cleaning:", nrow(House_Price), "\n")

cat("Columns before cleaning:", ncol(House_Price), "\n")


sum(duplicated(House_Price))

House_Price <- unique(House_Price)

sum(duplicated(House_Price))

cat("Rows after removing duplicates:", nrow(House_Price), "\n")


House_Price[] <- lapply(House_Price, function(x) {
  if (is.character(x)) {
    x <- trimws(x)
    x[x == ""] <- NA
  }
  return(x)
})

colSums(is.na(House_Price))

sum(is.na(House_Price))

sum(sapply(House_Price, function(x) {
  if (is.numeric(x)) sum(is.nan(x)) else 0
}))

sum(!complete.cases(House_Price))

House_Price <- na.omit(House_Price)

colSums(is.na(House_Price))

cat("Rows after removing missing values:", nrow(House_Price), "\n")


numeric_cols <- names(House_Price)[sapply(House_Price, is.numeric)]

for (col in numeric_cols) {
  Q1 <- quantile(House_Price[[col]], 0.25)
  Q3 <- quantile(House_Price[[col]], 0.75)
  IQR_value <- IQR(House_Price[[col]])
  
  lower <- Q1 - 1.5 * IQR_value
  upper <- Q3 + 1.5 * IQR_value
  
  outliers <- sum(House_Price[[col]] < lower |
                    House_Price[[col]] > upper)
  
  cat(col, "Outliers:", outliers, "\n")
}

cat("Final rows:", nrow(House_Price), "\n")

cat("Final columns:", ncol(House_Price), "\n")

write.csv(House_Price, "House_Price_Cleaned.csv", row.names = FALSE)


dim(House_Price)

nrow(House_Price)

ncol(House_Price)

names(House_Price)

str(House_Price)

sapply(House_Price, class)

summary(House_Price)

head(House_Price)

# 1. Price Distribution (Histogram)
hist(
  House_Price$Price,
  col = "steelblue",
  border = "white",
  main = "Distribution of House Prices",
  xlab = "Price",
  ylab = "Frequency"
)

# 2. Prices by Bedroom Count (Boxplot)
boxplot(
  Price ~ factor(Bedrooms),
  data = House_Price,
  xlab = "Number of Bedrooms",
  ylab = "Price",
  main = "House Prices by Bedroom Count",
  col = "lightgreen"
)

# 3. Prices by Condition Rating (Boxplot)
boxplot(
  Price ~ factor(Condition),
  data = House_Price,
  xlab = "Condition Rating",
  ylab = "Price",
  main = "House Prices by Condition Rating",
  col = "lightcoral"
)

# 4. Living Area vs. Price (Scatter Plot)
plot(
  House_Price$Living_Area,
  House_Price$Price,
  xlab = "Living Area",
  ylab = "Price",
  main = "Living Area vs. House Price",
  col = "darkblue",
  pch = 19
)
# 5. علاقة الـ numerical attributes بالـ Price

# الأعمدة الرقمية بس
num_data <- House_Price[sapply(House_Price, is.numeric)]

# الـ correlation مع الـ Price
cor_with_price <- cor(num_data)[, "Price"]

# شيل الـ Price نفسه
cor_with_price <- cor_with_price[names(cor_with_price) != "Price"]

# ترتيب من الأقوى للأضعف
cor_with_price <- sort(cor_with_price, decreasing = TRUE)

round(cor_with_price, 2)

barplot(
  cor_with_price,
  main = "Correlation of Numerical Attributes with Price",
  ylab = "Correlation with Price",
  col = "steelblue",
  las = 2
)

# 6. الـ Price حسب فترة البناء

# أقل وأكبر سنة بناء
summary(House_Price$Year_Built)

# تحويل السنة لـ decade
decade <- floor(House_Price$Year_Built / 10) * 10

# عدد البيوت في كل decade
table(decade)

boxplot(
  House_Price$Price ~ decade,
  main = "House Prices by Construction Decade",
  xlab = "Construction Decade",
  ylab = "Price",
  col = "khaki",
  las = 2
)

# الـ median لكل decade
tapply(House_Price$Price, decade, median)


#---------------------------------------------------------

#  K-Means Clustering - House Price data (simple version)

# 1. Load the cleaned data
House_Price <- read.csv("House_Price_Cleaned.csv")
head(House_Price)

# 2. Choose the variables for clustering
#    Land_Area is left out: it has almost no relationship with the other
#    variables and it has extreme values that would pull the cluster centers
cluster_vars <- c("Price", "Bedrooms", "Bathrooms", "Living_Area",
                  "Floors", "Condition", "Year_Built")
cluster_data <- House_Price[, cluster_vars]

# 3. Scale the variables (so Price does not dominate the small ones like Condition)
scaled_data <- scale(cluster_data)

# 4. Choose K with the elbow method
#    Run kmeans for K = 1 to 8 and save the total within-cluster sum of squares
set.seed(123)
km1 <- kmeans(scaled_data, centers = 1, nstart = 25)
km2 <- kmeans(scaled_data, centers = 2, nstart = 25)
km3 <- kmeans(scaled_data, centers = 3, nstart = 25)
km4 <- kmeans(scaled_data, centers = 4, nstart = 25)
km5 <- kmeans(scaled_data, centers = 5, nstart = 25)
km6 <- kmeans(scaled_data, centers = 6, nstart = 25)
km7 <- kmeans(scaled_data, centers = 7, nstart = 25)
km8 <- kmeans(scaled_data, centers = 8, nstart = 25)

wss <- c(km1$tot.withinss, km2$tot.withinss, km3$tot.withinss, km4$tot.withinss,
         km5$tot.withinss, km6$tot.withinss, km7$tot.withinss, km8$tot.withinss)
print(wss)

# 5. Elbow plot
plot(1:8, wss, type = "b",
     xlab = "Number of clusters (K)",
     ylab = "Total within-cluster sum of squares",
     main = "Elbow Method")

# 6. Final model with K = 4 (we already ran it above as km4)
final_model <- km4

# 7. Add the cluster number to the data
House_Price$Cluster <- final_model$cluster
head(House_Price)

# 8. Cluster sizes
print(final_model$size)

# 9. Cluster centers (scaled values)
print(round(final_model$centers, 2))

# 10. Cluster centers in the original units (easier to read)
#     Take the houses of each cluster, then the average of each variable
cluster1 <- House_Price[House_Price$Cluster == 1, ]
cluster2 <- House_Price[House_Price$Cluster == 2, ]
cluster3 <- House_Price[House_Price$Cluster == 3, ]
cluster4 <- House_Price[House_Price$Cluster == 4, ]

centers_original <- rbind(
  Cluster1 = colMeans(cluster1[, cluster_vars]),
  Cluster2 = colMeans(cluster2[, cluster_vars]),
  Cluster3 = colMeans(cluster3[, cluster_vars]),
  Cluster4 = colMeans(cluster4[, cluster_vars])
)
print(round(centers_original, 1))

# 11. Land_Area was not used in clustering, but we can still check it
mean(cluster1$Land_Area)
mean(cluster2$Land_Area)
mean(cluster3$Land_Area)
mean(cluster4$Land_Area)

# 12. Visualization: Living_Area vs Price, each cluster in a different color
#     log = "y" makes the Price axis a log scale, so the few very expensive
#     houses do not squash all the other points
plot(House_Price$Living_Area, House_Price$Price,
     col = House_Price$Cluster, pch = 19, log = "y",
     xlab = "Living Area", ylab = "Price (log scale)",
     main = "K-Means Clusters (K = 4)")
legend("bottomright", legend = c("Cluster 1", "Cluster 2", "Cluster 3", "Cluster 4"),
       col = 1:4, pch = 19)
# Decision Tree 
# install.packages(c("rpart", "rpart.plot"))   # run once if needed

library(rpart)
library(rpart.plot)

#---------------------------------------------------------

# 1. Load the cleaned data
House_Price <- read.csv("House_Price_Cleaned.csv")
str(House_Price)

# 2. Create Price_Class using quantile cutoffs (33rd and 66th percentile)
#    so each class has about 1/3 of the houses
cutoffs <- quantile(House_Price$Price, probs = c(0, 1/3, 2/3, 1))
print(cutoffs)

House_Price$Price_Class <- cut(House_Price$Price,
                               breaks = cutoffs,
                               labels = c("Low", "Medium", "High"),
                               include.lowest = TRUE)

table(House_Price$Price_Class)

# 3. Remove Price from the predictors (otherwise the tree just reads the answer)
tree_data <- House_Price[, names(House_Price) != "Price"]

# 4. Split into training (70%) and test (30%)
set.seed(123)
train_index <- sample(1:nrow(tree_data), size = 0.7 * nrow(tree_data))
train <- tree_data[train_index, ]
test  <- tree_data[-train_index, ]

nrow(train)
nrow(test)

# 5. Build the classification tree
tree_model <- rpart(Price_Class ~ ., data = train, method = "class")

# 6. Display the tree
rpart.plot(tree_model, type = 2, extra = 104, main = "Decision Tree for Price_Class")

# 7. Predict on the test set
pred <- predict(tree_model, newdata = test, type = "class")

# 8. Confusion matrix
conf_matrix <- table(Actual = test$Price_Class, Predicted = pred)
print(conf_matrix)

# 9. Test accuracy
accuracy <- sum(diag(conf_matrix)) / sum(conf_matrix)
cat("Test accuracy:", round(accuracy, 4), "\n")

# 10. Accuracy for each class (how many of each actual class were predicted correctly)
class_accuracy <- diag(conf_matrix) / rowSums(conf_matrix)
print(round(class_accuracy, 3))

# 11. Which variables helped the tree most
print(tree_model$variable.importance)
print(tree_model)