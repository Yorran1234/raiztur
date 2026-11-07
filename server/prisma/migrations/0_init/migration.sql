-- CreateTable
CREATE TABLE "users" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "passwordHash" TEXT,
    "cpfCnpj" TEXT,
    "phone" TEXT,
    "role" TEXT NOT NULL DEFAULT 'PRODUCER',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "properties" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "circuitName" TEXT,
    "city" TEXT,
    "state" TEXT,
    "currentDailyRate" DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    "projectedRate" DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    "occupancyRate" DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    "monthlyRevenue" DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    "totalRooms" INTEGER NOT NULL DEFAULT 1,
    "description" TEXT,
    "coverImageUrl" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "properties_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "credit_offers" (
    "id" TEXT NOT NULL,
    "bankName" TEXT NOT NULL,
    "lineName" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "maxAmount" TEXT NOT NULL,
    "maxAmountNumeric" DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    "interestRate" TEXT NOT NULL,
    "rateHighlight" TEXT NOT NULL,
    "gracePeriod" TEXT NOT NULL,
    "maxTerm" TEXT NOT NULL,
    "approvalChance" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "brandColorHex" TEXT NOT NULL,
    "bankIconName" TEXT NOT NULL,
    "isPreApproved" BOOLEAN NOT NULL DEFAULT false,
    "cardTitle" TEXT NOT NULL,
    "cardFlag" TEXT NOT NULL DEFAULT 'Mastercard',
    "cardGradientStart" TEXT NOT NULL,
    "cardGradientEnd" TEXT NOT NULL,
    "cardLastDigits" TEXT NOT NULL DEFAULT '0000',
    "highlights" TEXT[],
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "credit_offers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "credit_simulations" (
    "id" TEXT NOT NULL,
    "userId" TEXT,
    "creditOfferId" TEXT NOT NULL,
    "requestedAmount" DOUBLE PRECISION NOT NULL,
    "termMonths" INTEGER NOT NULL,
    "estimatedInstallment" DOUBLE PRECISION NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'DRAFT',
    "destinationNotes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "credit_simulations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "renovation_plans" (
    "id" TEXT NOT NULL,
    "userId" TEXT,
    "propertyId" TEXT,
    "title" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "estimatedCost" DOUBLE PRECISION NOT NULL,
    "estimatedRoiMonths" INTEGER NOT NULL,
    "newDailyRateGoal" DOUBLE PRECISION NOT NULL,
    "aiDiagnosis" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'PLANNED',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "renovation_plans_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "renovation_items" (
    "id" TEXT NOT NULL,
    "renovationPlanId" TEXT NOT NULL,
    "actionTitle" TEXT NOT NULL,
    "estimatedValue" DOUBLE PRECISION NOT NULL,
    "isCompleted" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "renovation_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tutorial_videos" (
    "id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "channelName" TEXT NOT NULL,
    "channelAvatar" TEXT NOT NULL,
    "isVerified" BOOLEAN NOT NULL DEFAULT true,
    "duration" TEXT NOT NULL,
    "views" TEXT NOT NULL,
    "publishedAgo" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "likesCount" TEXT NOT NULL,
    "mentorRole" TEXT NOT NULL,
    "thumbnailGradientStart" TEXT NOT NULL,
    "thumbnailGradientEnd" TEXT NOT NULL,
    "visualIconName" TEXT NOT NULL,
    "actionPlan" TEXT[],
    "videoUrl" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "tutorial_videos_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "users_cpfCnpj_key" ON "users"("cpfCnpj");

-- AddForeignKey
ALTER TABLE "properties" ADD CONSTRAINT "properties_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "credit_simulations" ADD CONSTRAINT "credit_simulations_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "credit_simulations" ADD CONSTRAINT "credit_simulations_creditOfferId_fkey" FOREIGN KEY ("creditOfferId") REFERENCES "credit_offers"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "renovation_plans" ADD CONSTRAINT "renovation_plans_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "renovation_plans" ADD CONSTRAINT "renovation_plans_propertyId_fkey" FOREIGN KEY ("propertyId") REFERENCES "properties"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "renovation_items" ADD CONSTRAINT "renovation_items_renovationPlanId_fkey" FOREIGN KEY ("renovationPlanId") REFERENCES "renovation_plans"("id") ON DELETE CASCADE ON UPDATE CASCADE;

