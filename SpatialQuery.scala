package cse511

import org.apache.spark.sql.SparkSession

object SpatialQuery extends App {

  def runRangeQuery(spark: SparkSession, pointsFile: String, queryRectangle: String): Long = {
    val pointsDataFrame = spark.read.format("com.databricks.spark.csv").option("delimiter", "\t").option("header", "false").load(pointsFile)
    pointsDataFrame.createOrReplaceTempView("points")

    spark.udf.register("ST_Contains", (rectangle: String, point: String) => {
      val rectCoords = rectangle.split(",").map(_.toDouble)
      val (xMin, yMin, xMax, yMax) = (rectCoords(0), rectCoords(1), rectCoords(2), rectCoords(3))
      val pointCoords = point.split(",").map(_.toDouble)
      val (x, y) = (pointCoords(0), pointCoords(1))
      x >= xMin && x <= xMax && y >= yMin && y <= yMax
    })

    val resultDataFrame = spark.sql(s"SELECT * FROM points WHERE ST_Contains('$queryRectangle', points._c0)")
    resultDataFrame.show()
   resultDataFrame.count()
  }

  def runRangeJoinQuery(spark: SparkSession, pointsFile: String, rectanglesFile: String): Long = {
    val pointsDataFrame = spark.read.format("com.databricks.spark.csv").option("delimiter", "\t").option("header", "false").load(pointsFile)
    pointsDataFrame.createOrReplaceTempView("points")

    val rectanglesDataFrame = spark.read.format("com.databricks.spark.csv").option("delimiter", "\t").option("header", "false").load(rectanglesFile)
    rectanglesDataFrame.createOrReplaceTempView("rectangles")

    spark.udf.register("ST_Contains", (rectangle: String, point: String) => {
      val rectCoords = rectangle.split(",").map(_.toDouble)
      val (xMin, yMin, xMax, yMax) = (rectCoords(0), rectCoords(1), rectCoords(2), rectCoords(3))
      val pointCoords = point.split(",").map(_.toDouble)
      val (x, y) = (pointCoords(0), pointCoords(1))
      x >= xMin && x <= xMax && y >= yMin && y <= yMax
    })

    val resultDataFrame = spark.sql("SELECT * FROM rectangles r, points p WHERE ST_Contains(r._c0, p._c0)")
    resultDataFrame.show()
    resultDataFrame.count()
  }

  def runDistanceQuery(spark: SparkSession, pointsFile: String, referencePoint: String, maxDistance: String): Long = {
    val pointsDataFrame = spark.read.format("com.databricks.spark.csv").option("delimiter", "\t").option("header", "false").load(pointsFile)
    pointsDataFrame.createOrReplaceTempView("points")

    spark.udf.register("ST_Within", (point1: String, point2: String, distance: Double) => {
      val p1Coords = point1.split(",").map(_.toDouble)
      val p2Coords = point2.split(",").map(_.toDouble)
      val euclideanDistance = Math.sqrt(Math.pow(p2Coords(0) - p1Coords(0), 2) + Math.pow(p2Coords(1) - p1Coords(1), 2))
      euclideanDistance <= distance
    })

    val resultDataFrame = spark.sql(s"SELECT * FROM points WHERE ST_Within(points._c0, '$referencePoint', $maxDistance)")
    resultDataFrame.show()
    resultDataFrame.count()
  }

    def runDistanceJoinQuery(spark: SparkSession, arg1: String, arg2: String, arg3: String): Long = {
    val pointDf1 = spark.read.format("com.databricks.spark.csv").option("delimiter","\t").option("header","false").load(arg1)
    pointDf1.createOrReplaceTempView("point1")

    val pointDf2 = spark.read.format("com.databricks.spark.csv").option("delimiter","\t").option("header","false").load(arg2)
    pointDf2.createOrReplaceTempView("point2")

    spark.udf.register("ST_Within", (pointString1: String, pointString2: String, distance: Double) => {
      val p1Coords = pointString1.split(",").map(_.toDouble)
      val p2Coords = pointString2.split(",").map(_.toDouble)

      val euclideanDistance = Math.sqrt(Math.pow(p2Coords(0) - p1Coords(0), 2) + Math.pow(p2Coords(1) - p1Coords(1), 2))
      euclideanDistance <= distance
    })

    val resultDf = spark.sql(s"select * from point1 p1, point2 p2 where ST_Within(p1._c0, p2._c0, $arg3)")
    resultDf.show()

    resultDf.count()
  }
}
